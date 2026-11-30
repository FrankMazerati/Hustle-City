# SAM Three-Agent Autonomous Build Pipeline

**Target model:** One Hustle City Super Agent system with three distinct execution roles: Builder, QA & Repair, and Supervisor & Integration. These are coordinated agent roles, not a return to the retired 17-agent workforce.

## Required production loop

```text
Creator's major assignment
        |
Supervisor creates prioritized backlog + dependency graph
        |
Builder claims Build N, writes real source code in isolated workspace
        |                         Builder claims Build N+1 when independent
        v
QA Agent inspects Build N, runs checks, repairs defects, reruns checks
        |
        +-- FAIL --> Builder rework queue --> QA re-inspection
        |
        +-- PASS --> Supervisor independently checks QA evidence
                           |
                    integration checks
                           |
                    commit / push approved code
                           |
                    next package
```

The executable runner uses three persistent worker loops. Builder can create the next package while QA inspects an earlier package and Supervisor integrates a previously approved package. Each package has its own Git worktree; the local Ollama server may serialize model inference depending on its hardware/configuration. A package with unresolved dependencies cannot be integrated early.

## Work-cycle policy
- Each build task has a maximum 20-minute execution window; this is a cap, not a promise of completion.
- The Supervisor runs the overall session for a configured multi-hour window (default target: 4 hours), with graceful stop and durable checkpoints.
- Use bounded concurrency based on actual CPU/RAM/GPU capacity. Never assume multiple full model instances fit on the device.
- QA repair loops have a configurable attempt limit. Repeated failure becomes blocked and escalates rather than looping forever.
- Process queued work continuously until the session deadline, stop request, empty ready queue, or a safety blocker.
- Persist task states, agent events, patch artifacts, test logs, checkpoints, and integration commit IDs in the repository/runtime data store.

## Package state machine

`queued -> building -> qa_pending -> qa_rework -> qa_pending -> supervisor_pending -> integrating -> integrated`

Terminal/exception states: `blocked`, `failed`, `cancelled`. Every transition must be recorded with timestamp, actor, source revision, and reason. QA and Supervisor are separate approval gates.

## Agent contracts
- Builder: `agents/runtime/hustle-city/BUILDER_AGENT.md`
- QA & Repair: `agents/runtime/hustle-city/QA_REPAIR_AGENT.md`
- Supervisor & Integration: `agents/runtime/hustle-city/SUPERVISOR_INTEGRATION_AGENT.md`

## GitHub visibility
Every integrated package must have a traceable commit and changed-file history in the Hustle City repository. Prefer an integration branch for cross-cutting work; low-risk direct-main integration is permitted only under the creator's existing delegation and after all gates pass. Never push unreviewed Builder output.

## Start command target
The local command is `python3 -m scripts.sam_super_agent start --hours 4 --title "City foundation" --task "..."`. It launches the Builder, QA/Repair, and Supervisor/Integration worker loops, asks the Supervisor to plan batches, and runs until the session deadline, stop request, or completed backlog. Use `python3 -m scripts.sam_super_agent status` to inspect and `python3 -m scripts.sam_super_agent stop` to request a graceful stop. The GitHub Actions workflow also listens for an owner-authored issue whose title begins `[SAM START 1H]` through `[SAM START 6H]`. ChatGPT can initiate that issue from the conversation using the connected GitHub issue action; the issue event then starts the workflow on the registered self-hosted runner. Manual workflow dispatch is also available. The runner does not depend on this chat remaining open.

## Activation prerequisites (not yet satisfied by repository commits alone)
1. Register the local workstation as a trusted GitHub self-hosted runner with label `hustle-city`; install Python, Git, Ollama and a verified model; configure the local runner variables `SAM_OLLAMA_MODEL` and optionally `OLLAMA_HOST`.
2. Run a harmless end-to-end sample task on the ZBook. The GitHub-hosted Python compilation and repository unit tests passed, but patch generation, QA repair, Supervisor review, local branch push and main integration still require a real self-hosted run.
3. Install Unreal Engine and its matching C++ toolchain; create and source-control the actual Unreal project. The current repository contains an Unreal target README but no `.uproject` file.
4. The current runner executes portable Python tests; Unreal compilation, Blueprint validation and asset import require the actual Unreal project and workstation toolchain.

Until these prerequisites pass, the agents are specified but not activated. Do not report that unattended city construction is running.

## Important implementation limits

- The model-based roles are separate prompts/workers, but they currently share one configured Ollama model. Three concurrent HTTP requests may be serialized or resource-limited by Ollama; configure concurrency only after workstation testing.
- The Builder may edit only allowlisted text-source paths. It cannot create binary meshes, textures, audio, or Unreal `.uasset` files.
- Builder interruption is preserved as a blocked worktree for inspection; QA and Supervisor checkpoints can resume automatically.
- Low-risk Supervisor-approved packages are tested again after merge before pushing `main`. High-risk or held packages are pushed to a review branch and not merged.
- The chat-to-workflow dispatch action is not available through the current GitHub tool connection. Use the GitHub Actions manual start button or local CLI until that bridge is added.


## Four-agent architecture update (2026-11-30)\n\nThe creator has directed the production system to add a Knowledge Agent as the fourth role. Its initial role contract, knowledge service, conversation source register and seed are documented in AI/KNOWLEDGE/ and agents/runtime/hustle-city/KNOWLEDGE_AGENT.md. The current runner remains a three-worker executable until the Knowledge worker and persistent cross-agent message bus are integrated and tested. Do not describe the four-agent runtime as active yet.\n