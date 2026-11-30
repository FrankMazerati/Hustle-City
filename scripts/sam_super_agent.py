"""Local-first three-role Hustle City autonomous build pipeline.

Requires Python 3.11+, git, and a reachable local Ollama server.
The runner never reads secrets into model prompts and only accepts text patches
inside the explicit source allowlist. See the pipeline spec for limitations.
"""
from __future__ import annotations
import argparse, json, os, re, sqlite3, subprocess, sys, time, urllib.request, urllib.error, uuid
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
MODEL = os.getenv("SAM_OLLAMA_MODEL", "").strip()
OLLAMA = os.getenv("OLLAMA_HOST", "http://127.0.0.1:11434").rstrip("/")

def utc():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")

class PipelineError(RuntimeError): pass

def git(*args, cwd=ROOT, check=True):
    p = subprocess.run(["git", *args], cwd=cwd, text=True, capture_output=True)
    if check and p.returncode:
        raise PipelineError(f"git {' '.join(args[:3])} failed: {p.stderr[-1600:]}")
    return p

def model_json(role, system, prompt, timeout=MAX_TASK_SECONDS):
    if not MODEL:
        raise PipelineError("SAM_OLLAMA_MODEL is not set. No model/provider was contacted.")
    body = json.dumps({"model": MODEL, "stream": False,
        "format": "json", "options": {"temperature": 0.1},
        "messages": [{"role":"system","content":system},{"role":"user","content":prompt}]}).encode()
    req = urllib.request.Request(OLLAMA + "/api/chat", data=body, headers={"Content-Type":"application/json"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r: data=json.loads(r.read().decode())
    except (urllib.error.URLError, TimeoutError) as e:
        raise PipelineError(f"Local Ollama unavailable or timed out: {type(e).__name__}") from None
    raw=(data.get("message") or {}).get("content","").strip()
    try: return json.loads(raw)
    except json.JSONDecodeError: raise PipelineError(f"{role} returned invalid JSON; package held.") from None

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
def next_job():
    with sqlite3.connect(DB) as c:
        c.row_factory=sqlite3.Row
        r=c.execute("""SELECT * FROM jobs WHERE status IN ('queued','qa_pending','supervisor_pending')
          ORDER BY CASE status WHEN 'qa_pending' THEN 0 WHEN 'supervisor_pending' THEN 1 ELSE 2 END,
          priority,created LIMIT 1""").fetchone()
        if not r:return None
        if r["status"]=="queued":
            c.execute("UPDATE jobs SET status='building',updated=? WHERE id=?",(utc(),r["id"]))
        return dict(r)

def recover_interrupted():
    # A process death during source editing is not guessed away: preserve its
    # worktree and mark it for inspection. QA/supervisor checkpoints resume.
    with sqlite3.connect(DB) as c:
        rows=c.execute("SELECT id FROM jobs WHERE status='building'").fetchall()
        for (jid,) in rows:
            c.execute("UPDATE jobs SET status='blocked',error=?,updated=? WHERE id=?",
              ("Runner stopped during Builder phase; inspect preserved worktree before retry.",utc(),jid))
            c.execute("INSERT INTO events(job_id,actor,event,detail,created) VALUES(?,?,?,?,?)",
              (jid,"recovery","blocked_after_interruption","Builder checkpoint requires manual inspection.",utc()))

def read_context():
    p=ROOT/"AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md"
    if not p.exists(): raise PipelineError("Master project context is missing.")
    return p.read_text(encoding="utf-8")[:55000]

def validate_patch(patch):
    if not isinstance(patch,str) or not patch.strip() or len(patch)>180000:
        raise PipelineError("Patch missing or exceeds 180 KB.")
    if not patch.startswith("diff --git "):
        raise PipelineError("Only unified git diff patches are accepted.")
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

def apply_patch(folder, patch):
    paths=validate_patch(patch)
    patchfile=STATE/"incoming.patch"; patchfile.write_text(patch,encoding="utf-8")
    git("apply","--check",str(patchfile),cwd=folder)
    git("apply",str(patchfile),cwd=folder)
    changed=git("diff","--name-only",cwd=folder).stdout.splitlines()
    if not changed or any(p not in paths for p in changed):
        raise PipelineError("Applied patch touched unexpected files.")
    return paths

def run_tests(folder):
    # Run portable repository tests. No test files means no QA pass.
    tests=list((folder/"tests").glob("test_*.py")) if (folder/"tests").exists() else []
    if not tests: return {"passed":False,"exit_code":-1,"output":"No tests/test_*.py files found; QA cannot pass."}
    p=subprocess.run([sys.executable,"-m","unittest","discover","-s","tests","-v"],cwd=folder,text=True,capture_output=True,timeout=MAX_TASK_SECONDS)
    return {"passed":p.returncode==0,"exit_code":p.returncode,"output":(p.stdout+"\n"+p.stderr)[-12000:]}

def build(job, context):
    branch,folder=worktree(job["id"])
    update(job["id"],"building",branch=branch)
    system=("You are the Hustle City BUILDER role. Produce actual source-code changes, not plans. "
      "Return JSON only: {\"summary\":\"...\",\"patch\":\"<unified git diff>\"}. "
      "Use only paths under SHARED_CORE/, tools/shared_core/, tests/, ENGINE/unreal/Source/, ENGINE/unreal/Config/. "
      "Do not edit scripts, workflows, agent prompts, secrets, generated/binary assets, or canon. "
      "Preserve existing interfaces and decisions. If task cannot be safely implemented, return an empty patch and explain in summary.")
    prompt=f"TASK {job['title']}\n{job['task']}\n\nPROJECT CONTEXT\n{context}\n\nCURRENT TREE\n{git('status','--short',cwd=folder).stdout}\nReturn a minimal testable patch."
    result=model_json("Builder",system,prompt)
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
        tests=run_tests(folder)
        system=("You are an independent Hustle City QA & REPAIR role, not the Builder. Inspect the complete patch and test evidence. "
          "Return JSON only: {\"decision\":\"pass\"|\"repair\"|\"block\",\"findings\":\"...\",\"repair_patch\":\"<unified git diff or empty>\"}. "
          "Approve only when implementation is correct, in scope, compatible, and tests pass. If fixable, supply a minimal patch using only the allowed source paths. "
          "Never waive failing tests or invent test evidence.")
        prompt=f"TASK:\n{job['task']}\nPATCH:\n{diff[:45000]}\nAUTOMATED TESTS:\n{json.dumps(tests)}\nPROJECT CONTEXT:\n{context}"
        verdict=model_json("QA",system,prompt)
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
        apply_patch(folder,repair)
        git("add","--",*validate_patch(repair),cwd=folder)
        git("commit","-m",f"fix({job['id']}): QA repair {attempt+1}",cwd=folder)
        event(job["id"],"qa","repair_applied",str(verdict.get("findings",""))[:1000])
    raise PipelineError("QA repair loop exhausted.")

def supervisor_integrate(job, folder, branch, qa, context):
    diff=git("diff","origin/main...HEAD",cwd=folder).stdout
    system=("You are the Hustle City SUPERVISOR / SUPER QA / INTEGRATION role. Independently review the complete patch and QA evidence. "
      "Return JSON only: {\"decision\":\"integrate\"|\"hold\",\"risk\":\"low\"|\"high\",\"findings\":\"...\"}. "
      "Hold if scope, compatibility, safety, QA evidence, or dependencies are inadequate. High-risk work must remain on its branch for creator review.")
    verdict=model_json("Supervisor",system,f"TASK:\n{job['task']}\nPATCH:\n{diff[:45000]}\nQA REPORT:\n{json.dumps(qa)}\nCONTEXT:\n{context}")
    report={"decision":verdict.get("decision"),"risk":verdict.get("risk"),"findings":verdict.get("findings",""),"branch":branch}
    p=LOGS/f"{job['id']}-supervisor.json"; p.write_text(json.dumps(report,indent=2),encoding="utf-8")
    if verdict.get("decision")!="integrate":
        update(job["id"],"creator_review",supervisor_report=str(p.relative_to(ROOT)))
        return "creator_review"
    # Always publish the reviewed branch. Only low-risk work may auto-integrate to main.
    git("push","-u","origin",branch,cwd=folder)
    if verdict.get("risk")!="low":
        update(job["id"],"published_for_review",supervisor_report=str(p.relative_to(ROOT)))
        return "published_for_review"
    git("checkout","main")
    git("pull","--ff-only","origin","main")
    git("merge","--no-ff",branch,"-m",f"integrate({job['id']}): {job['title'][:55]}")
    git("push","origin","main")
    update(job["id"],"integrated",supervisor_report=str(p.relative_to(ROOT)))
    return "integrated"

def process(job, context):
    try:
        if job["status"]=="building":
            folder,branch,summary=build(job,context)
            qa=qa_repair(job,folder,context)
        else:
            folder=ROOT/job["package"]
            branch=job["branch"]
            if not folder.is_dir() or not branch:
                raise PipelineError("Saved checkpoint is missing its worktree or branch.")
            if job["status"]=="qa_pending":
                qa=qa_repair(job,folder,context)
            else:
                report_path=ROOT/job["qa_report"]
                qa=json.loads(report_path.read_text(encoding="utf-8"))
        result=supervisor_integrate(job,folder,branch,qa,context)
        event(job["id"],"supervisor","completed",result)
    except Exception as e:
        update(job["id"],"blocked",error=f"{type(e).__name__}: {e}")
        event(job["id"],"pipeline","blocked",str(e)[:1500])
        raise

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
        done=[dict(r) for r in c.execute("SELECT title,status FROM jobs WHERE status IN ('integrated','published_for_review','creator_review') ORDER BY created")]
        queued=[dict(r) for r in c.execute("SELECT title,status FROM jobs WHERE status IN ('queued','building','qa_pending','supervisor_pending')")]
    system=("You are the Hustle City Supervisor planning agent. Break the creator's large assignment into the next small, independently testable implementation tasks. "
      "Return JSON only: {\"tasks\":[{\"title\":\"...\",\"task\":\"...\",\"priority\":10}]}. "
      "Create 3 to 6 tasks per batch, or an empty list if the assignment is substantially complete. "
      "Each task must produce a real code change and tests, be narrow enough for one bounded build cycle, and use only SHARED_CORE/, tools/shared_core/, tests/, ENGINE/unreal/Source/, or ENGINE/unreal/Config/. "
      "Do not assign Unreal compilation until an actual .uproject and toolchain exist. Do not modify canon, secrets, workflows, or this runtime. Avoid duplicating completed or queued work.")
    prompt=f"CREATOR'S OVERALL ASSIGNMENT:\n{goal}\n\nPLANNING ROUND: {round_number}\nCOMPLETED/PUBLISHED TASKS:\n{json.dumps(done)}\n\nALREADY QUEUED TASKS:\n{json.dumps(queued)}\n\nPROJECT CONTEXT:\n{context}\n\nPlan the next batch only."
    result=model_json("Supervisor Planner",system,prompt)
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
    try: fd=os.open(LOCK,os.O_CREAT|os.O_EXCL|os.O_WRONLY,0o600)
    except FileExistsError: raise PipelineError("Super Agent lock exists; inspect status and process before restarting.")
    os.write(fd,f"{os.getpid()} {utc()}".encode()); os.close(fd)
    deadline=time.monotonic()+max(0.1,min(hours,12))*3600
    try:
        recover_interrupted()
        context=read_context()
        if task:
            (STATE/"active_goal.json").write_text(json.dumps({"title":title,"task":task,"started":utc()},indent=2),encoding="utf-8")
        goal_file=STATE/"active_goal.json"
        if not goal_file.exists():
            raise PipelineError("No active assignment. Start with --task or enqueue tasks first.")
        goal=json.loads(goal_file.read_text(encoding="utf-8"))
        completed=0
        planning_round=1
        planned=plan_batch(goal["task"],context,planning_round) if task else []
        if not planned and task:
            raise PipelineError("Supervisor could not create an implementation backlog.")
        STOP.unlink(missing_ok=True)
        while time.monotonic()<deadline and not STOP.exists():
            hb={"pid":os.getpid(),"state":"active","heartbeat":utc(),"completed_this_session":completed,"planning_round":planning_round,"model":MODEL or None}
            (STATE/"heartbeat.json").write_text(json.dumps(hb,indent=2),encoding="utf-8")
            job=next_job()
            if not job:
                planning_round+=1
                if planning_round>4:
                    break
                planned=plan_batch(goal["task"],context,planning_round)
                if not planned:
                    break
                continue
            try:
                process(job,context); completed+=1
            except Exception as e:
                print(f"BLOCKED {job['id']}: {e}",file=sys.stderr)
                continue
        reason="stop_requested" if STOP.exists() else "time_budget_or_backlog_complete"
        print(f"Session ended ({reason}). Completed {completed} package(s).")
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
