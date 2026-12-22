# Sam Agent Server & Local Model Assignment

## Goal
Prepare Sam to coordinate the 12 named Hustle City specialists through one local-first Agent Server on the Windows ZBook. The server must schedule specialist jobs; specialists are role profiles, not 12 simultaneously loaded model processes.

## Architecture decision
Use the existing **Hustle City Super Agent self-hosted GitHub Actions runner** as the first Agent Server host, installed on the ZBook and labelled `hustle-city`. It is the local execution host for Sam's queue, worktrees and tools. Ollama and LM Studio/Bionic remain model-serving backends. Do not install a second competing orchestration server until the existing runner/runtime has been audited and activated.

- **Coordinator:** Sam, one persistent orchestration identity and queue owner.
- **Specialists:** 12 named role profiles from `NAMED_AGENT_ROSTER.md`.
- **Execution:** one accountable specialist per package; independent QA by Lockdown.
- **Persistence:** existing SQLite pipeline state/checkpoints under `data/sam/`.
- **Source control:** isolated worktrees and branches; no direct main push by specialists.
- **Model serving:** Ollama at `http://127.0.0.1:11434`; LM Studio native API at `http://127.0.0.1:1235`.
- **Budget:** local-only, zero-dollar. No paid API fallback or external data transfer.

## Model pool (last inventory recorded; verify on workstation before activation)

| Profile ID | Exact model identifier | Provider | Intended use |
|---|---|---|---|
| `fast-local` | `qwen3.5:4b` | Ollama | Sam coordinator, quick planning, task routing, Route's routine checks |
| `builder-local` | `qwen3.8:27b` | Ollama | Complex engineering, world systems, gameplay and implementation |
| `review-local` | `gemma4:12b` | Ollama | Routine QA, creative review, NPC/fashion/venue design and multimodal reasoning |
| `deep-review-local` | `google/gemma-4-26b-a4b-qat` | LM Studio/Bionic | Escalated architectural/code review and difficult QA only |
| `fast-lmstudio` | `qwen3.5-4b` | LM Studio/Bionic | Optional compatibility/backup profile; duplicates the small Qwen capability and is not a separate specialist model |

An embedding model is also recorded in the LM Studio inventory, but it is not a chat/reasoning model and is not counted in the five chat-model deployments above.

## Agent-to-model assignments

| Agent | Default profile | Escalation / notes |
|---|---|---|
| Sam | `fast-local` | Route complex task decomposition to `builder-local`; Sam remains coordinator, not a parallel builder. |
| Atlas | `builder-local` | `deep-review-local` for world architecture review. |
| Bricks | `builder-local` | `review-local` for quick street/block design critique. |
| Blueprint | `review-local` | `builder-local` for complex building systems or implementation. |
| Vibe | `review-local` | `builder-local` for simulation architecture. |
| Stitch | `review-local` | `builder-local` for asset pipeline/tooling. |
| Motion | `builder-local` | `review-local` for animation concept/asset review. |
| Torque | `builder-local` | `review-local` for vehicle concept and specification review. |
| Tracks | `builder-local` | `review-local` for transit concept and route review. |
| Route | `fast-local` | `builder-local` for traffic/pathfinding implementation. |
| Ace | `builder-local` | `review-local` for player experience and activity review. |
| Spark | `review-local` | `builder-local` for event simulation architecture. |
| Lockdown | `review-local` | `deep-review-local` for final escalated QA; never review its own changes. |

## Hardware-aware scheduling

The laptop has 64 GB system RAM, Intel i7-1270P and Intel Iris Xe integrated graphics (no dedicated AI GPU). Avoid loading all models at once.

1. Keep `fast-local` available for Sam's quick coordination when practical.
2. Run one heavyweight model job at a time. Do not run Qwen 27B and Gemma 26B concurrently.
3. Use `builder-local` for implementation; unload it before escalating to `deep-review-local`.
4. Use `review-local` for normal QA and specialist design work; do not keep 12 copies loaded.
5. Use one worker process per loaded model initially. Queue excess tasks rather than creating RAM pressure.
6. Keep the 65,536 context setting for the Gemma 26B large-document workflow; use smaller contexts for routine tasks where supported.
7. Measure tokens/sec, time-to-first-token, RAM and context before changing GPU offload or batch settings.

## Runtime work required before activation

The current `scripts/sam_super_agent.py` uses one `SAM_OLLAMA_MODEL` for its Builder, QA and Supervisor loops. Therefore the roster and model table do **not** yet implement per-agent routing. Sam's assigned infrastructure task must:
- Audit the existing pipeline, legacy Trinity references and model router before changing runtime code.
- Add validated named-agent registry loading and role-to-profile routing.
- Add provider adapters for Ollama `/api/chat` and LM Studio native `/api/v1/chat` (do not assume OpenAI-compatible protocol for the native endpoint).
- Add queue leases, per-model concurrency locks, resource-aware load/unload policy, timeouts, bounded retries and durable checkpoints.
- Keep Sam's coordinator profile separate from specialist execution profiles.
- Map specialist task scopes to allowed repository paths and tools; Lockdown gets read/test/review permissions, not unrestricted writes.
- Add unit tests for routing, unavailable models, quota/connection failures, model contention, role permissions and safe fallback.
- Add a health-check command reporting model IDs, provider reachability, loaded status and available RAM without exposing secrets.
- Verify every model ID with `ollama list` / `lms ls` and live inference tests on the ZBook before marking it verified.
- Preserve current branch protections and creator approval gates.

## Activation gate
Do not enable the specialists or start an unattended build until:
- ZBook is online and runner reports Idle/Online with label `hustle-city`.
- Ollama and LM Studio endpoints pass local health checks.
- All required model identifiers are verified on the machine.
- Routing and permission tests pass.
- A short smoke task runs through Sam → specialist → Lockdown → Sam and produces traceable logs.
- Creator reviews the final server configuration and approves activation.

## Current status
**Configuration proposal committed to this branch only. Agent Server is not yet running.** The ZBook was offline at the latest connection check, so no local service installation, model verification or runner activation could be performed in this session.
