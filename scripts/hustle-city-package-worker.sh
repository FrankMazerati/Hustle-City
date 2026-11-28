#!/usr/bin/env bash
# Dedicated Gemini (Worker A) / OpenRouter (Worker B) package runner.
set -euo pipefail

ROLE="${1:-}"
PACKAGE_ID="${2:-}"
if [[ "$ROLE" != "A" && "$ROLE" != "B" ]]; then
  echo "Usage: $0 A|B HC-P00" >&2
  exit 2
fi
if [[ -z "$PACKAGE_ID" ]]; then
  echo "A package ID is required." >&2
  exit 2
fi

QUEUE="automation/HUSTLE_CITY_PACKAGE_PIPELINE.json"
if [[ ! -f "$QUEUE" ]]; then
  echo "Missing package queue: $QUEUE" >&2
  exit 2
fi

python3 - "$ROLE" "$PACKAGE_ID" "$QUEUE" <<'PY'
import json, sys
role, package_id, path = sys.argv[1:]
with open(path, encoding="utf-8") as f:
    q = json.load(f)
packages = q["package_order"]
ledger = q["package_ledger"]
ids = [p[0] for p in packages]
if package_id not in ids:
    raise SystemExit(f"Unknown package ID: {package_id}")
idx = ids.index(package_id)
entry = ledger[idx]
cursor = q["pipeline_cursor"]
if role == "A":
    max_index = cursor["next_b_package_index"] + q["relay_rules"]["max_pipeline_depth"]
    if idx > max_index:
        raise SystemExit(f"Worker A is limited to one package ahead. Requested index {idx}; maximum currently allowed {max_index}.")
    if idx > 0 and ledger[idx-1]["a_status"] not in ("a_accepted", "integrated"):
        raise SystemExit(f"Previous A package {ids[idx-1]} has not passed its handoff gate.")
    if entry["a_status"] not in ("queued", "rework_required", "a_in_progress"):
        raise SystemExit(f"Worker A cannot start {package_id} from state {entry['a_status']}.")
else:
    expected = cursor["next_b_package_index"]
    if idx != expected:
        raise SystemExit(f"Worker B must consume package index {expected} ({ids[expected]}), not {package_id}.")
    if entry["a_status"] != "a_accepted":
        raise SystemExit(f"Worker B is blocked until {package_id} has an accepted Worker A handoff.")
    if idx > 0 and ledger[idx-1]["integration_status"] != "integrated":
        raise SystemExit(f"Previous package {ids[idx-1]} has not been integrated.")
    if entry["b_status"] not in ("blocked_waiting_for_a_handoff", "rework_required", "b_in_progress"):
        raise SystemExit(f"Worker B cannot start {package_id} from state {entry['b_status']}.")
print(f"Preflight passed: Worker {role}, {package_id}")
PY


python3 - "$ROLE" "$PACKAGE_ID" "$QUEUE" <<'PY'
import json, sys
from datetime import datetime, timezone
role, package_id, path = sys.argv[1:]
with open(path, encoding="utf-8") as f:
    q = json.load(f)
entry = next(x for x in q["package_ledger"] if x["package_id"] == package_id)
entry["a_status" if role == "A" else "b_status"] = "a_in_progress" if role == "A" else "b_in_progress"
entry["last_updated"] = datetime.now(timezone.utc).isoformat()
with open(path, "w", encoding="utf-8") as f:
    json.dump(q, f, indent=2)
    f.write("\\n")
PY

PACKAGE_PROMPT="Execute package $PACKAGE_ID only. Read docs/PROJECT_SCOPE_MASTER.md, automation/HUSTLE_CITY_PACKAGE_PIPELINE.json, the role instructions, the project master context, decision log and all relevant subsystem specs. Follow the package contract, update only your package ledger status and handoff manifest, and never claim unverified engine/build results."

if [[ "$ROLE" == "A" ]]; then
  : "${GEMINI_API_KEY:?GEMINI_API_KEY secret is required for Worker A}"
  command -v gemini >/dev/null 2>&1 || { echo "Gemini CLI is not installed." >&2; exit 3; }
  PROMPT_FILE="agents/runtime/hustle-city/WORKER_A_GEMINI.md"
  gemini --model "${GEMINI_MODEL:-gemini-2.5-flash}" --yolo -p "$PACKAGE_PROMPT Read and obey $PROMPT_FILE."
else
  : "${OPENROUTER_API_KEY:?OPENROUTER_API_KEY secret is required for Worker B}"
  command -v aider >/dev/null 2>&1 || { echo "Aider is not installed." >&2; exit 3; }
  PROMPT_FILE="agents/runtime/hustle-city/WORKER_B_OPENROUTER.md"
  OPENROUTER_API_KEY="$OPENROUTER_API_KEY" aider --model "${OPENROUTER_MODEL:-openrouter/deepseek/deepseek-r1:free}" --yes --message "$PACKAGE_PROMPT Read and obey $PROMPT_FILE."
fi

python3 -m json.tool "$QUEUE" >/dev/null
echo "Worker $ROLE returned. Inspect changed files, ledger state and handoff evidence before accepting."
