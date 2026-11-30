# SAM Local Runtime — First Executable Foundation

**Status:** Runtime source and test cases are committed; test execution has not yet been verified in this environment. Device activation has not occurred.

This is the one-agent SAM runtime foundation. It does not activate IntelliSync's historical 17-role workforce and does not use Gemini/OpenRouter.

## What it provides

- Durable SQLite task queue and append-only task events.
- One active SAM process protected by an exclusive lock.
- Local-first Ollama chat adapter; no provider call occurs unless SAM_OLLAMA_MODEL is explicitly configured.
- A bounded task execution of up to 20 minutes.
- A hard independent-QA pause in this first, single-agent prototype. This behavior is superseded by the three-role pipeline design in `SAM_THREE_AGENT_AUTONOMOUS_PIPELINE.md`.
- Proposal artifacts only. This first milestone does not edit game source, change canon, commit, merge, deploy, or spend money.
- Honest queue status and failure records.

## Commands

Run from the repository root:

```bash
python -m scripts.sam_runtime init
python -m scripts.sam_runtime enqueue --title "Task title" --task "Specific implementation request"
python -m scripts.sam_runtime run-cycle
python -m scripts.sam_runtime status
python -m scripts.sam_runtime qa-approve --task-id SAM-XXXXXXXXXXXX
python -m scripts.sam_runtime qa-rework --task-id SAM-XXXXXXXXXXXX --feedback "Specific fixes required"
```

Configure the local model in the host environment, not in Git:

```bash
export OLLAMA_HOST=http://127.0.0.1:11434
export SAM_OLLAMA_MODEL=qwen3:1.7b
```

Use a model that is actually installed and tested on the host. The example is not a claim that it is currently installed or suitable. Never paste API keys into task text or commit credentials.

## Current boundaries / next engineering work

1. The current runtime is a task-and-deliverable foundation, not a self-editing code agent. It cannot yet safely apply model-generated patches.
2. The three-role Builder → QA & Repair → Supervisor & Integration pipeline is specified in `SAM_THREE_AGENT_AUTONOMOUS_PIPELINE.md`; its executable orchestrator is not yet implemented.
3. The local runtime has not been run on the creator's tablet or expected laptop. Ollama availability, model inventory, performance and storage paths must be verified on that device.
4. A safe repository patch/apply layer, checkpoint recovery for interrupted tasks, heartbeat/stop controls, and a coordinator bridge are still required before continuous autonomous builds.
5. Gemini is not invoked. No consent to send repository context to Google has been given. No paid provider fallback exists.

The 20-minute setting is a maximum bounded execution window, not a promise that every task will take exactly 20 minutes. The original single-agent QA gate is a prototype limitation, not the desired final rolling pipeline.


## Current three-role runner

The first single-agent proposal runtime is superseded by `scripts/sam_super_agent.py`. Use the three-agent pipeline specification and runner instead. The runner has separate Builder, QA/Repair and Supervisor/Integration worker loops; this original script remains as a queue foundation and is not the production start command.
