"""Local-first three-role Hustle City autonomous build pipeline.

Requires Python 3.11+, git, and a reachable local Ollama server.
The runner never reads secrets into model prompts and only accepts text patches
inside the explicit source allowlist. See the pipeline spec for limitations.
"""
from __future__ import annotations
import argparse, json, os, re, sqlite3, subprocess, sys, time, urllib.request, urllib.error, uuid, threading
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
STATE = ROOT / "data" / "sam"
DB = STATE / "pipeline.sqlite3"
LOGS = ROOT / "AI" / "SAM" / "PIPELINE_LOGS"
LOCK = STATE / "super-agent.lock"
STOP = STATE / "stop.requested"
MAX_TASK_SECONDS = 20 * 60
MAX_REPAIRS = 2
ALLOWED = ("SHARED_CORE/", "tools/shared_core/", "tests/", "ENGINE/unreal/Source/", "ENGINE/unreal/Config/")
PROTECTED = (".github/", "scripts/", "agents/runtime/", "AI/KNOWLEDGE/", "data/", ".git/")
MODEL_PROFILES = {
    "builder": os.getenv("SAM_MODEL_PRIMARY", "qwen3.8:27b"),
    "qa": os.getenv("SAM_MODEL_REVIEW", "gemma4:12b"),
    "supervisor": os.getenv("SAM_MODEL_FAST", "qwen3.5:4b"),
    "planner": os.getenv("SAM_MODEL_PRIMARY", "qwen3.8:27b"),
}
OLLAMA = os.getenv("OLLAMA_HOST", "http://127.0.0.1:11434").rstrip("/")
LMSTUDIO = os.getenv("SAM_LMSTUDIO_HOST", "http://127.0.0.1:1235").rstrip("/")
LMSTUDIO_QA_MODEL = os.getenv("SAM_LMSTUDIO_QA_MODEL", "google/gemma-4-26b-a4b-qat")
QA_PROVIDER = os.getenv("SAM_MODEL_REVIEW_PROVIDER", "lmstudio").lower()

def utc():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")

class PipelineError(RuntimeError): pass

def git(*args, cwd=ROOT, check=True):
    p = subprocess.run(["git", *args], cwd=cwd, text=True, capture_output=True)
    if check and p.returncode:
        raise PipelineError(f"git {' '.join(args[:3])} failed: {p.stderr[-1600:]}")
    return p

def _decode_model_json(raw, role):
    try:
        return json.loads(raw)
    except (json.JSONDecodeError, TypeError):
        # Some local instruct models wrap their JSON in a short preamble or fences.
        # Parse the first complete JSON object without accepting incomplete output.
        try:
            start = raw.index("{")
            value, _ = json.JSONDecoder().raw_decode(raw[start:])
            if isinstance(value, dict):
                return value
        except (ValueError, json.JSONDecodeError, TypeError):
            pass
        raise PipelineError(f"{role} returned invalid JSON; package held.") from None

def _lmstudio_json(system, prompt, timeout):
    # Native LM Studio API exposes an explicit reasoning="off" control.
    # This prevents Gemma from spending the entire output budget on hidden reasoning.
    body = json.dumps({
        "model": LMSTUDIO_QA_MODEL,
        "input": prompt,
        "system_prompt": system,
        "stream": False,
        "temperature": 0.1,
        "max_output_tokens": 4096,
        "reasoning": "off",
        "context_length": 8192,
        "store": False
    }).encode()
    req = urllib.request.Request(LMSTUDIO + "/api/v1/chat", data=body,
        headers={"Content-Type": "application/json"}, method="POST")
    with urllib.request.urlopen(req, timeout=timeout) as r:
        data = json.loads(r.read().decode())
    messages = [item.get("content", "") for item in data.get("output", []) if item.get("type") == "message"]
    raw = "\n".join(x for x in messages if x).strip()
    if not raw:
        raise PipelineError("LM Studio QA model returned no final message.")
    return _decode_model_json(raw, "LM Studio QA")
def model_json(role, system, prompt, timeout=MAX_TASK_SECONDS):
    if role.lower() == "qa" and QA_PROVIDER == "lmstudio":
        try:
            return _lmstudio_json(system, prompt, timeout)
        except (urllib.error.URLError, TimeoutError, PipelineError) as e:
            print(f"QA model fallback: LM Studio unavailable ({type(e).__name__}); using Ollama review model.", file=sys.stderr)
    model = MODEL_PROFILES.get(role.lower(), MODEL_PROFILES["planner"])
    token_budgets = {"builder": 8192, "qa": 4096, "supervisor": 2048, "planner": 2048}
    body = json.dumps({
        "model": model, "stream": False, "format": "json", "think": False,
        "options": {"temperature": 0.1, "num_predict": token_budgets.get(role.lower(), 2048), "num_ctx": 16384},
        "messages": [{"role":"system","content":system},{"role":"user","content":prompt}]
    }).encode()
    req = urllib.request.Request(OLLAMA + "/api/chat", data=body, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r: data=json.loads(r.read().decode())
    except (urllib.error.URLError, TimeoutError) as e:
        raise PipelineError(f"Local Ollama unavailable or timed out: {type(e).__name__}") from None
    raw=(data.get("message") or {}).get("content","").strip()
    if not raw: raise PipelineError(f"{role} model returned an empty response.")
    return _decode_model_json(raw, role)
def ensure_state():
    STATE.mkdir(parents=True, exist_ok=True); LOGS.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB) as c:
        c.execute("""CREATE TABLE IF NOT EXISTS jobs(
          id TEXT PRIMARY KEY, title TEXT NOT NULL, task TEXT NOT NULL, status TEXT NOT NULL,
          priority INTEGER NOT NULL DEFAULT 100, branch TEXT, package TEXT, qa_report TEXT,
          supervisor_report TEXT, error TEXT, created TEXT NOT NULL, updated TEXT NOT NULL)""")
        c.execute("""CREATE TABLE IF NOT EXISTS events(
          id INTEGER PRIMARY KEY AUTOINCREMENT, job_id TEXT, actor TEXT, event TEXT,
          detail TEXT, created TEXT NOT NULL)""")
        c.execute("CREATE INDEX IF NOT EXISTS jobs_status_priority ON jobs(status,priority,created)")

def event(jid, actor, name, detail=""):
    with sqlite3.connect(DB) as c:
        c.execute("INSERT INTO events(job_id,actor,event,detail,created) VALUES(?,?,?,?,?)",(jid,actor,name,detail[:6000],utc()))
def enqueue(title, task, priority=100):
    jid="HC-"+uuid.uuid4().hex[:10].upper()
    with sqlite3.connect(DB) as c:
        c.execute("INSERT INTO jobs(id,title,task,status,priority,created,updated) VALUES(?,?,?,'queued',?,?,?)",(jid,title,task,priority,utc(),utc()))
    event(jid,"supervisor","queued",title); return jid
def update(jid, status, **fields):
    fields["status"]=status; fields["updated"]=utc()
    cols=", ".join(f"{k}=?" for k in fields)
    with sqlite3.connect(DB) as c:
        c.execute(f"UPDATE jobs SET {cols} WHERE id=?",(*fields.values(),jid))
    event(jid,"pipeline",status,json.dumps(fields,ensure_ascii=False))
def claim_stage(source_status, working_status):
    with sqlite3.connect(DB) as c:
        c.row_factory=sqlite3.Row
        c.execute("BEGIN IMMEDIATE")
        r=c.execute("SELECT * FROM jobs WHERE status=? ORDER BY priority,created LIMIT 1",(source_status,)).fetchone()
        if not r:
            c.commit(); return None
        c.execute("UPDATE jobs SET status=?,updated=? WHERE id=? AND status=?",(working_status,utc(),r["id"],source_status))
        c.commit()
        job=dict(r); job["status"]=working_status
        return job

def recover_interrupted():
    # Preserve interrupted Builder work for inspection. QA/Supervisor checkpoints
    # are safe to retry because their inputs and package branch are durable.
    with sqlite3.connect(DB) as c:
        for jid, in c.execute("SELECT id FROM jobs WHERE status='building'").fetchall():
            c.execute("UPDATE jobs SET status='blocked',error=?,updated=? WHERE id=?",
              ("Runner stopped during Builder phase; inspect preserved worktree before retry.",utc(),jid))
            c.execute("INSERT INTO events(job_id,actor,event,detail,created) VALUES(?,?,?,?,?)",
              (jid,"recovery","blocked_after_interruption","Builder checkpoint requires manual inspection.",utc()))
        c.execute("UPDATE jobs SET status='qa_pending',updated=? WHERE status='qa_running'",(utc(),))
        c.execute("UPDATE jobs SET status='supervisor_pending',updated=? WHERE status='supervisor_running'",(utc(),))

def read_context():
    p=ROOT/"AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md"
    if not p.exists(): raise PipelineError("Master project context is missing.")
    return p.read_text(encoding="utf-8")[:55000]

def validate_patch(patch):
    if not isinstance(patch,str) or not patch.strip() or len(patch)>180000:
        raise PipelineError("Patch missing or exceeds 180 KB.")
    if not patch.startswith("diff --git ") or "GIT binary patch" in patch or "Binary files " in patch:
        raise PipelineError("Only textual unified git diff patches are accepted.")
    paths=[]
    for line in patch.splitlines():
        if line.startswith("diff --git "):
            m=re.match(r"diff --git a/(.+) b/(.+)$",line)
            if not m: raise PipelineError("Malformed diff path.")
            a,b=m.groups()
            for p in (a,b):
                if p.startswith("/") or ".." in Path(p).parts or "\\" in p:
                    raise PipelineError("Unsafe path in patch.")
                if p.startswith(PROTECTED) or not p.startswith(ALLOWED):
                    raise PipelineError(f"Path is outside the SAM source allowlist: {p}")
            if a!=b: raise PipelineError("Renames are not allowed in autonomous patches.")
            paths.append(a)
    if not paths: raise PipelineError("Patch contains no file changes.")
    return sorted(set(paths))

def worktree(jid):
    branch=f"sam/build-{jid.lower()}"
    folder=STATE/"worktrees"/jid
    folder.parent.mkdir(parents=True,exist_ok=True)
    if folder.exists(): raise PipelineError(f"Worktree already exists: {folder}")
    git("fetch","origin","main")
    git("worktree","add","-b",branch,str(folder),"origin/main")
    return branch,folder

def apply_patch(folder, patch, allowed_paths=None):
    paths=validate_patch(patch)
    if allowed_paths is not None and not set(paths).issubset(set(allowed_paths)):
        raise PipelineError("QA repair attempted to modify files outside the original package.")
    patchdir=STATE/"patches"; patchdir.mkdir(parents=True,exist_ok=True)
    patchfile=patchdir/(folder.name+"-"+uuid.uuid4().hex+".patch")
    patchfile.write_text(patch,encoding="utf-8")
    git("apply","--check",str(patchfile),cwd=folder)
    git("apply",str(patchfile),cwd=folder)
    changed=git("diff","--name-only",cwd=folder).stdout.splitlines()
    if not changed or any(p not in paths for p in changed):
        raise PipelineError("Applied patch touched unexpected files.")
    return paths

def run_tests(folder):
    # Run portable repository tests and the shared-core validator when present.
    tests=list((folder/"tests").glob("test_*.py")) if (folder/"tests").exists() else []
    if not tests: return {"passed":False,"exit_code":-1,"output":"No tests/test_*.py files found; QA cannot pass."}
    commands=[[sys.executable,"-m","unittest","discover","-s","tests","-v"]]
    if (folder/"tools/shared_core/validate.py").is_file() and (folder/"SHARED_CORE/examples").is_dir():
        commands.append([sys.executable,"tools/shared_core/validate.py","SHARED_CORE/examples"])
    logs=[]; codes=[]
    for command in commands:
        p=subprocess.run(command,cwd=folder,text=True,capture_output=True,timeout=MAX_TASK_SECONDS)
        codes.append(p.returncode); logs.append("$ "+" ".join(command)+"\n"+p.stdout+"\n"+p.stderr)
        if p.returncode: break
    return {"passed":all(code==0 for code in codes),"exit_code":next((x for x in codes if x),0),"output":"\n".join(logs)[-14000:]}

def build(job, context):
    branch,folder=worktree(job["id"])
    update(job["id"],"building",branch=branch,package=str(folder.relative_to(ROOT)))
    system=("You are the Hustle City BUILDER role. Produce actual source-code changes, not plans. "
      "Return JSON only: {\"summary\":\"...\",\"patch\":\"<unified git diff>\"}. "
      "Use only paths under SHARED_CORE/, tools/shared_core/, tests/, ENGINE/unreal/Source/, ENGINE/unreal/Config/. "
      "Do not edit scripts, workflows, agent prompts, secrets, generated/binary assets, or canon. "
      "Preserve existing interfaces and decisions. If task cannot be safely implemented, return an empty patch and explain in summary.")
    prompt=f"TASK {job['title']}\n{job['task']}\n\nPROJECT CONTEXT\n{context}\n\nCURRENT TREE\n{git('status','--short',cwd=folder).stdout}\nReturn a minimal testable patch."
    result=model_json("builder",system,prompt)
    patch=result.get("patch","")
    if not patch: raise PipelineError("Builder did not provide an implementation patch: "+str(result.get("summary",""))[:1000])
    apply_patch(folder,patch)
    # Commit only after the patch has been validated; package remains on isolated branch.
    git("add","--",*validate_patch(patch),cwd=folder)
    git("commit","-m",f"build({job['id']}): {job['title'][:60]}",cwd=folder)
    update(job["id"],"qa_pending",package=str(folder.relative_to(ROOT)),branch=branch)
    return folder,branch,result.get("summary","")

def qa_repair(job, folder, context):
    for attempt in range(MAX_REPAIRS+1):
        diff=git("diff","origin/main...HEAD",cwd=folder).stdout
        package_paths=validate_patch(diff)
        tests=run_tests(folder)
        system=("You are an independent Hustle City QA & REPAIR role, not the Builder. Inspect the complete patch and test evidence. "
          "Return JSON only: {\"decision\":\"pass\"|\"repair\"|\"block\",\"findings\":\"...\",\"repair_patch\":\"<unified git diff or empty>\"}. "
          "Approve only when implementation is correct, in scope, compatible, and tests pass. If fixable, supply a minimal patch using only the allowed source paths. "
          "Never waive failing tests or invent test evidence.")
        prompt=f"TASK:\n{job['task']}\nPATCH:\n{diff[:45000]}\nAUTOMATED TESTS:\n{json.dumps(tests)}\nPROJECT CONTEXT:\n{context}"
        verdict=model_json("qa",system,prompt)
        if verdict.get("decision")=="pass" and tests["passed"]:
            report={"decision":"pass","attempts":attempt,"findings":verdict.get("findings",""),"tests":tests}
            p=LOGS/f"{job['id']}-qa.json"; p.write_text(json.dumps(report,indent=2),encoding="utf-8")
            update(job["id"],"supervisor_pending",qa_report=str(p.relative_to(ROOT)))
            return report
        if verdict.get("decision")=="block":
            raise PipelineError("QA blocked package: "+str(verdict.get("findings",""))[:1200])
        repair=verdict.get("repair_patch","")
        if not repair or attempt>=MAX_REPAIRS:
            raise PipelineError("QA could not repair package within retry limit. "+str(verdict.get("findings",""))[:1200])
        apply_patch(folder,repair,allowed_paths=package_paths)
        git("add","--",*validate_patch(repair),cwd=folder)
        git("commit","-m",f"fix({job['id']}): QA repair {attempt+1}",cwd=folder)
        event(job["id"],"qa","repair_applied",str(verdict.get("findings",""))[:1000])
    raise PipelineError("QA repair loop exhausted.")

def supervisor_integrate(job, folder, branch, qa, context):
    diff=git("diff","origin/main...HEAD",cwd=folder).stdout
    system=("You are the Hustle City SUPERVISOR / SUPER QA / INTEGRATION role. Independently review the complete patch and QA evidence. "
      "Return JSON only: {\"decision\":\"integrate\"|\"hold\",\"risk\":\"low\"|\"high\",\"findings\":\"...\"}. "
      "Hold if scope, compatibility, safety, QA evidence, or dependencies are inadequate. High-risk work must remain on its branch for creator review.")
    verdict=model_json("supervisor",system,f"TASK:\n{job['task']}\nPATCH:\n{diff[:45000]}\nQA REPORT:\n{json.dumps(qa)}\nCONTEXT:\n{context}")
    report={"decision":verdict.get("decision"),"risk":verdict.get("risk"),"findings":verdict.get("findings",""),"branch":branch}
    p=LOGS/f"{job['id']}-supervisor.json"; p.write_text(json.dumps(report,indent=2),encoding="utf-8")
    if verdict.get("decision")!="integrate":
        git("push","-u","origin",branch,cwd=folder)
        update(job["id"],"creator_review",supervisor_report=str(p.relative_to(ROOT)))
        return "creator_review"
    # Always publish the reviewed branch. Only low-risk work may auto-integrate to main.
    git("push","-u","origin",branch,cwd=folder)
    if verdict.get("risk")!="low":
        update(job["id"],"published_for_review",supervisor_report=str(p.relative_to(ROOT)))
        return "published_for_review"
    integration=STATE/"worktrees"/(job["id"]+"-integration")
    if integration.exists(): raise PipelineError("Integration worktree already exists; inspect before retry.")
    git("fetch","origin","main")
    git("worktree","add","--detach",str(integration),"origin/main")
    try:
        git("merge","--no-ff",branch,"-m",f"integrate({job['id']}): {job['title'][:55]}",cwd=integration)
        combined_tests=run_tests(integration)
        if not combined_tests["passed"]:
            raise PipelineError("Post-merge integration tests failed; main was not updated. "+combined_tests["output"][-1800:])
        git("push","origin","HEAD:refs/heads/main",cwd=integration)
    finally:
        git("worktree","remove","--force",str(integration),check=False)
    update(job["id"],"integrated",supervisor_report=str(p.relative_to(ROOT)))
    git("worktree","remove","--force",str(folder),check=False)
    return "integrated"

def worker_loop(role, source_status, working_status, context, stop_event, deadline):
    while not stop_event.is_set() and time.monotonic()<deadline and not STOP.exists():
        job=claim_stage(source_status,working_status)
        if not job:
            stop_event.wait(0.75); continue
        try:
            folder=ROOT/job["package"] if job.get("package") else None
            branch=job.get("branch")
            if role=="builder":
                build(job,context)
            elif role=="qa":
                if not folder or not folder.is_dir() or not branch:
                    raise PipelineError("QA checkpoint missing package worktree or branch.")
                qa_repair(job,folder,context)
            elif role=="supervisor":
                if not folder or not folder.is_dir() or not branch or not job.get("qa_report"):
                    raise PipelineError("Supervisor checkpoint missing package, branch, or QA report.")
                report=json.loads((ROOT/job["qa_report"]).read_text(encoding="utf-8"))
                result=supervisor_integrate(job,folder,branch,report,context)
                event(job["id"],"supervisor","completed",result)
        except Exception as e:
            update(job["id"],"blocked",error=f"{type(e).__name__}: {e}")
            event(job["id"],role+"_agent","blocked",str(e)[:1500])


def status():
    ensure_state()
    with sqlite3.connect(DB) as c:
        c.row_factory=sqlite3.Row
        rows=[dict(x) for x in c.execute("SELECT id,title,status,branch,error,updated FROM jobs ORDER BY created DESC LIMIT 40")]
        counts={r["status"]:r["n"] for r in c.execute("SELECT status,COUNT(*) n FROM jobs GROUP BY status")}
    heartbeat=STATE/"heartbeat.json"
    print(json.dumps({"counts":counts,"jobs":rows,"heartbeat":json.loads(heartbeat.read_text()) if heartbeat.exists() else None},indent=2))

def plan_batch(goal, context, round_number):
    with sqlite3.connect(DB) as c:
        c.row_factory=sqlite3.Row
        done=[dict(r) for r in c.execute("SELECT title,status FROM jobs WHERE status IN ('integrated','published_for_review','creator_review','blocked') ORDER BY created")]
        queued=[dict(r) for r in c.execute("SELECT title,status FROM jobs WHERE status IN ('queued','building','qa_pending','supervisor_pending')")]
    system=("You are the Hustle City Supervisor planning agent. Break the creator's large assignment into the next small, independently testable implementation tasks. "
      "Return JSON only: {\"tasks\":[{\"title\":\"...\",\"task\":\"...\",\"priority\":10}]}. "
      "Create 3 to 6 tasks per batch, or an empty list if the assignment is substantially complete. "
      "Each task must produce a real code change and tests, be narrow enough for one bounded build cycle, and use only SHARED_CORE/, tools/shared_core/, tests/, ENGINE/unreal/Source/, or ENGINE/unreal/Config/. "
      "Do not assign Unreal compilation until an actual .uproject and toolchain exist. Do not modify canon, secrets, workflows, or this runtime. Avoid duplicating completed or queued work.")
    prompt=f"CREATOR'S OVERALL ASSIGNMENT:\n{goal}\n\nPLANNING ROUND: {round_number}\nPREVIOUSLY COMPLETED OR BLOCKED TASKS:\n{json.dumps(done)}\n\nALREADY QUEUED TASKS:\n{json.dumps(queued)}\n\nPROJECT CONTEXT:\n{context}\n\nPlan the next batch only."
    result=model_json("planner",system,prompt)
    tasks=result.get("tasks",[])
    if not isinstance(tasks,list): raise PipelineError("Supervisor planner returned invalid task list.")
    created=[]
    for item in tasks[:6]:
        if not isinstance(item,dict) or not str(item.get("title","")).strip() or not str(item.get("task","")).strip():
            continue
        created.append(enqueue(str(item["title"])[:140],str(item["task"])[:8000],int(item.get("priority",100))))
    event("BACKLOG","supervisor","planned_batch",f"round={round_number}; jobs={created}")
    return created

def start(hours, task, title):
    ensure_state()
    STATE.mkdir(parents=True,exist_ok=True)
    if LOCK.exists():
        try:
            old_pid=int(LOCK.read_text(encoding="utf-8").split()[0])
            os.kill(old_pid,0)
        except ProcessLookupError:
            LOCK.unlink(missing_ok=True)
        except (ValueError, IndexError, PermissionError):
            raise PipelineError("Existing lock cannot be safely classified; inspect before removing it.")
    try: fd=os.open(LOCK,os.O_CREAT|os.O_EXCL|os.O_WRONLY)
    except FileExistsError: raise PipelineError("Super Agent is already running.")
    os.write(fd,f"{os.getpid()} {utc()}".encode()); os.close(fd)
    deadline=time.monotonic()+max(0.1,min(hours,6))*3600
    stop_event=threading.Event()
    try:
        recover_interrupted()
        context=read_context()
        if task:
            (STATE/"active_goal.json").write_text(json.dumps({"title":title,"task":task,"started":utc()},indent=2),encoding="utf-8")
        goal_file=STATE/"active_goal.json"
        if not goal_file.exists():
            raise PipelineError("No active assignment. Start with --task or enqueue tasks first.")
        goal=json.loads(goal_file.read_text(encoding="utf-8"))
        if task:
            initial=plan_batch(goal["task"],context,1)
            if not initial: raise PipelineError("Supervisor could not create an implementation backlog.")
        # Three persistent role loops: Builder, QA/Repair, Supervisor/Integration.
        # Separate Git worktrees prevent one package from overwriting another.
        threads=[
            threading.Thread(target=worker_loop,args=("builder","queued","building",context,stop_event,deadline),daemon=True),
            threading.Thread(target=worker_loop,args=("qa","qa_pending","qa_running",context,stop_event,deadline),daemon=True),
            threading.Thread(target=worker_loop,args=("supervisor","supervisor_pending","supervisor_running",context,stop_event,deadline),daemon=True),
        ]
        for t in threads:t.start()
        planning_round=1
        while time.monotonic()<deadline and not STOP.exists():
            with sqlite3.connect(DB) as c:
                counts={r[0]:r[1] for r in c.execute("SELECT status,COUNT(*) FROM jobs GROUP BY status")}
            hb={"pid":os.getpid(),"state":"active","heartbeat":utc(),"counts":counts,"planning_round":planning_round,"models":MODEL_PROFILES}
            (STATE/"heartbeat.json").write_text(json.dumps(hb,indent=2),encoding="utf-8")
            active=sum(counts.get(x,0) for x in ("queued","building","qa_pending","qa_running","supervisor_pending","supervisor_running"))
            if active==0:
                planning_round+=1
                if planning_round>50: break
                batch=plan_batch(goal["task"],context,planning_round)
                if not batch: break
            time.sleep(5)
        stop_event.set()
        for t in threads:t.join(timeout=MAX_TASK_SECONDS+30)
        reason="stop_requested" if STOP.exists() else "time_budget_or_backlog_complete"
        print(f"Session ended ({reason}). Agent threads stopped. Check status for package outcomes.")
    finally:
        (STATE/"heartbeat.json").write_text(json.dumps({"pid":os.getpid(),"state":"stopped","heartbeat":utc()},indent=2),encoding="utf-8")
        try: os.unlink(LOCK)
        except FileNotFoundError: pass

def main(argv=None):
    p=argparse.ArgumentParser(description="Hustle City three-role Super Agent")
    sub=p.add_subparsers(dest="cmd",required=True)
    s=sub.add_parser("start"); s.add_argument("--hours",type=float,default=4); s.add_argument("--task",default=""); s.add_argument("--title",default="Creator-assigned Hustle City development")
    q=sub.add_parser("enqueue"); q.add_argument("--title",required=True); q.add_argument("--task",required=True); q.add_argument("--priority",type=int,default=100)
    sub.add_parser("status")
    sub.add_parser("stop")
    args=p.parse_args(argv)
    try:
        if args.cmd=="start": start(args.hours,args.task,args.title)
        elif args.cmd=="enqueue": ensure_state(); print(enqueue(args.title,args.task,args.priority))
        elif args.cmd=="status": status()
        elif args.cmd=="stop":
            ensure_state(); STOP.write_text(utc(),encoding="utf-8")
            print("Stop requested. The active task will finish its current safe checkpoint.")
        return 0
    except (PipelineError,OSError,ValueError) as e:
        print("SAM:",e,file=sys.stderr); return 2

if __name__=="__main__": raise SystemExit(main())
