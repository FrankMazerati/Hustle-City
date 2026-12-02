# Local SAM ↔ Supabase Runtime Bridge

The Hustle City super-agent remains **one local SAM agent using Ollama**. This bridge lets that trusted workstation claim backend runtime proposals from Supabase without putting a service key in the Unreal client or asking the model to write canonical game state.

## What it does

- Claims only `event_evaluation`, `relationship_update`, `story_eligibility`, and `maintenance` jobs from the Supabase runtime queue.
- Copies each claimed job into the existing local SQLite SAM queue.
- Uses the existing `scripts/sam_runtime.py` runner and local Ollama model.
- Keeps generated work as a proposal artifact.
- Pushes the artifact back to the remote job only after the independent local QA gate marks the task `approved`.
- Returns local failures to Supabase so its retry/backoff policy can run.

The scheduled database worker handles `memory_ingestion` jobs separately. The local bridge deliberately does not claim them.

## Trusted workstation configuration

Set these environment variables on the private SAM workstation only:

- `SUPABASE_URL`: project URL.
- `SUPABASE_SERVICE_ROLE_KEY`: Supabase service-role key, stored in the workstation's protected environment/secret store.
- `SAM_OLLAMA_MODEL`: the installed local Ollama model name.
- Optional `OLLAMA_HOST`: defaults to `http://127.0.0.1:11434`.

Never commit these values, print them in logs, put them in an Unreal config shipped to players, or use the service-role key in a game client. The bridge uses Python's standard library; it adds no paid model provider and has no cloud-model fallback.

## Commands

From the repository root, a trusted creator/agent can enqueue a proposal job, then pull it:

```bash
python scripts/sam_supabase_bridge.py enqueue --job-key "district-event-review-001" --job-type event_evaluation --payload-json '{"event_key":"authored_event_key"}'
```

From the repository root:

```bash
python scripts/sam_supabase_bridge.py pull --limit 5
python scripts/sam_runtime.py run-once
python scripts/sam_runtime.py status
python scripts/sam_runtime.py qa-approve --task-id SAM-XXXXXXXXXXXX
python scripts/sam_supabase_bridge.py push
```

Or run one bounded cycle:

```bash
python scripts/sam_supabase_bridge.py cycle --limit 5
```

A cycle claims remote jobs, runs at most one local task, and pushes only previously QA-approved or failed work. A newly generated proposal remains in `qa_pending`; approve it independently with the local SAM QA command, then run `push` to return it to Supabase.

## Important safety boundary

A completed remote job means **a QA-approved proposal was delivered**, not that the world was changed. The bridge never inserts NPC memories, edits knowledge claims, changes relationships, changes story canon, grants currency, transfers ownership, or edits repository source. Those actions require separate trusted implementation and creator approval.

The local SQLite queue and artifact files remain on the workstation. Supabase stores the remote job state and the approved proposal artifact text. No local key is stored in the SQLite database.

## Current scope and limitations

- Remote job types supported: event evaluation, relationship update proposals, story eligibility proposals, and maintenance proposals.
- NPC memory ingestion is handled by the scheduled database worker and requires evidence provenance.
- No background daemon is started automatically. Use the `cycle` command manually or schedule it on the trusted workstation after confirming Ollama and the local QA process are reliable.
- The bridge has unit tests with mocked HTTP responses. It has not yet been run against the user's workstation or a real local Ollama installation.
