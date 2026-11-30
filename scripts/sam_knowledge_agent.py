"""SAM Knowledge Agent: local-first project memory, retrieval, packages and message bus.

Python standard library only. This module does not access ChatGPT's private chat archive.
Original conversation ingestion requires an authorized platform history connector.
"""
from __future__ import annotations
import argparse, json, re, sqlite3, uuid
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "sam" / "knowledge.sqlite3"
DOCS = [ROOT / "AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md",
        ROOT / "AI/KNOWLEDGE/KNOWLEDGE_SEED.md",
        ROOT / "AI/KNOWLEDGE/KNOWLEDGE_AGENT_SYSTEM.md",
        ROOT / "docs/DECISION_LOG.md",
        ROOT / "docs/PROJECT_SCOPE_MASTER.md"]
AGENTS = ("knowledge", "builder", "quality", "supervisor")
RECORD_TYPES = {"creator_decision","approved_canon","proposal","rejected","superseded",
                "implementation_fact","test_evidence","open_question","conflict"}
APPROVALS = {"approved","proposed","rejected","superseded","unverified","needs_creator"}

def now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")

def connect():
    DB.parent.mkdir(parents=True, exist_ok=True)
    c = sqlite3.connect(DB)
    c.row_factory = sqlite3.Row
    return c

def init():
    with connect() as c:
        c.executescript("""
        CREATE TABLE IF NOT EXISTS sources(
          source_id TEXT PRIMARY KEY, title TEXT NOT NULL, source_type TEXT NOT NULL,
          status TEXT NOT NULL, uri TEXT, coverage TEXT, created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS records(
          record_id TEXT PRIMARY KEY, domain TEXT NOT NULL, entity TEXT NOT NULL,
          statement TEXT NOT NULL, record_type TEXT NOT NULL, approval_state TEXT NOT NULL,
          source_id TEXT, source_title TEXT, source_timestamp TEXT, supersedes TEXT,
          related_records TEXT NOT NULL DEFAULT '[]', confidence TEXT NOT NULL DEFAULT 'unverified',
          notes TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
        CREATE INDEX IF NOT EXISTS records_domain_entity ON records(domain,entity);
        CREATE TABLE IF NOT EXISTS packages(
          package_id TEXT PRIMARY KEY, title TEXT NOT NULL, status TEXT NOT NULL,
          manifest TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS messages(
          message_id TEXT PRIMARY KEY, sender TEXT NOT NULL, recipient TEXT NOT NULL,
          message_type TEXT NOT NULL, package_id TEXT, thread_id TEXT,
          payload TEXT NOT NULL, status TEXT NOT NULL, created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL);
        CREATE INDEX IF NOT EXISTS messages_recipient_status ON messages(recipient,status,created_at);
        CREATE TABLE IF NOT EXISTS document_index(
          path TEXT PRIMARY KEY, title TEXT NOT NULL, content TEXT NOT NULL,
          indexed_at TEXT NOT NULL);
        """)
    return {"database":str(DB),"status":"initialized"}

def index_docs():
    init()
    count=0
    with connect() as c:
        for p in DOCS:
            if p.is_file():
                body=p.read_text(encoding="utf-8",errors="replace")
                c.execute("INSERT INTO document_index(path,title,content,indexed_at) VALUES(?,?,?,?) "
                          "ON CONFLICT(path) DO UPDATE SET title=excluded.title,content=excluded.content,indexed_at=excluded.indexed_at",
                          (str(p.relative_to(ROOT)),p.stem,body,now()))
                count+=1
    return {"indexed_documents":count}

def add_record(record):
    init()
    if record.get("record_type") not in RECORD_TYPES: raise ValueError("invalid record_type")
    if record.get("approval_state") not in APPROVALS: raise ValueError("invalid approval_state")
    rid=record.get("record_id") or "K-"+uuid.uuid4().hex[:12].upper()
    required=("domain","entity","statement")
    if any(not str(record.get(k,"")).strip() for k in required): raise ValueError("domain, entity and statement are required")
    stamp=now()
    with connect() as c:
        c.execute("""INSERT INTO records(record_id,domain,entity,statement,record_type,approval_state,
        source_id,source_title,source_timestamp,supersedes,related_records,confidence,notes,created_at,updated_at)
        VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
        (rid,record["domain"],record["entity"],record["statement"],record["record_type"],
         record["approval_state"],record.get("source_id"),record.get("source_title"),
         record.get("source_timestamp"),record.get("supersedes"),
         json.dumps(record.get("related_records",[])),record.get("confidence","unverified"),
         record.get("notes",""),stamp,stamp))
    return {"record_id":rid,"status":"stored"}

def search(query, limit=20, approved_only=False):
    init()
    terms=[t.lower() for t in re.findall(r"[\w'-]+",query) if len(t)>1]
    if not terms: return {"query":query,"results":[]}
    results=[]
    with connect() as c:
        for r in c.execute("SELECT * FROM records ORDER BY updated_at DESC"):
            if approved_only and r["approval_state"]!="approved": continue
            hay=" ".join(str(r[k] or "") for k in ("domain","entity","statement","record_type","source_title","notes")).lower()
            score=sum(hay.count(t) for t in terms)
            if score: results.append((score,{"record_id":r["record_id"],"domain":r["domain"],
                "entity":r["entity"],"statement":r["statement"],"record_type":r["record_type"],
                "approval_state":r["approval_state"],"source_id":r["source_id"],
                "source_title":r["source_title"],"confidence":r["confidence"]}))
        for d in c.execute("SELECT * FROM document_index"):
            hay=(d["title"]+" "+d["content"]).lower()
            score=sum(hay.count(t) for t in terms)
            if score:
                snippets=[]
                low=d["content"].lower()
                for term in terms:
                    pos=low.find(term)
                    if pos>=0: snippets.append(d["content"][max(0,pos-180):pos+420].replace("\n"," "))
                    if len(snippets)>=2: break
                results.append((score,{"document":d["path"],"title":d["title"],"snippets":snippets}))
    results.sort(key=lambda x:x[0],reverse=True)
    return {"query":query,"results":[r for _,r in results[:limit]]}

def create_package(manifest):
    init()
    required=("title","objective","scope","builder_instructions","qa_acceptance")
    if any(not manifest.get(k) for k in required): raise ValueError("package missing required fields: "+", ".join(required))
    if manifest.get("unresolved_required_decisions"): raise ValueError("package blocked by unresolved required decisions")
    pid=manifest.get("package_id") or "HC-KNOW-"+uuid.uuid4().hex[:8].upper()
    manifest["package_id"]=pid
    manifest.setdefault("status","draft")
    stamp=now()
    with connect() as c:
        for dep in manifest.get("prerequisites",[]):
            row=c.execute("SELECT status FROM packages WHERE package_id=?",(dep,)).fetchone()
            if not row or row["status"]!="integrated":
                raise ValueError("prerequisite is not integrated: "+dep)
        c.execute("INSERT INTO packages(package_id,title,status,manifest,created_at,updated_at) VALUES(?,?,?,?,?,?)",
                  (pid,manifest["title"],manifest["status"],json.dumps(manifest,ensure_ascii=False),stamp,stamp))
    return {"package_id":pid,"status":manifest["status"],"manifest":manifest}

def send_message(sender,recipient,message_type,payload,package_id=None,thread_id=None):
    init()
    if sender not in AGENTS or recipient not in AGENTS: raise ValueError("unknown agent")
    mid="MSG-"+uuid.uuid4().hex[:12].upper()
    stamp=now()
    with connect() as c:
        c.execute("INSERT INTO messages VALUES(?,?,?,?,?,?,?,?,?,?)",
                  (mid,sender,recipient,message_type,package_id,thread_id,
                   json.dumps(payload,ensure_ascii=False),"pending",stamp,stamp))
    return {"message_id":mid,"status":"pending"}

def inbox(agent, limit=30):
    if agent not in AGENTS: raise ValueError("unknown agent")
    init()
    with connect() as c:
        rows=c.execute("SELECT * FROM messages WHERE recipient=? AND status IN ('pending','acknowledged') ORDER BY created_at LIMIT ?",(agent,limit)).fetchall()
    return [dict(r) for r in rows]

def respond(message_id, status, response=None):
    if status not in ("acknowledged","answered","closed"): raise ValueError("invalid response status")
    with connect() as c:
        row=c.execute("SELECT payload FROM messages WHERE message_id=?",(message_id,)).fetchone()
        if not row: raise ValueError("message not found")
        payload=json.loads(row["payload"])
        if response is not None: payload["response"]=response
        c.execute("UPDATE messages SET status=?,payload=?,updated_at=? WHERE message_id=?",
                  (status,json.dumps(payload,ensure_ascii=False),now(),message_id))
    return {"message_id":message_id,"status":status}

def main():
    ap=argparse.ArgumentParser(description="SAM Knowledge Agent local knowledge service")
    sub=ap.add_subparsers(dest="command",required=True)
    sub.add_parser("init")
    sub.add_parser("index")
    s=sub.add_parser("search"); s.add_argument("query"); s.add_argument("--limit",type=int,default=20); s.add_argument("--approved-only",action="store_true")
    s=sub.add_parser("inbox"); s.add_argument("agent",choices=AGENTS)
    args=ap.parse_args()
    if args.command=="init": out=init()
    elif args.command=="index": out=index_docs()
    elif args.command=="search": out=search(args.query,args.limit,args.approved_only)
    else: out=inbox(args.agent)
    print(json.dumps(out,ensure_ascii=False,indent=2))

if __name__=="__main__": main()
