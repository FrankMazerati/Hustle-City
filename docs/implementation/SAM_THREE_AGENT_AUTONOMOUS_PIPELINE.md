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

The Builder must not wait for every previous package to finish QA before beginning the next independent task. The pipeline may overlap Builder, QA, and Supervisor work, but file ownership and dependencies must prevent conflicting writes. A package with unresolved dependencies cannot be integrated early.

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
The intended creator-facing operation is one command: **Start Hustle City Super Agent**. It should launch the local workstation runner, load the approved backlog, and run the pipeline for the configured session. The runner must use local Ollama by default and the workstation's existing Git authentication. It must not depend on this chat remaining open.

## Activation prerequisites (not yet satisfied by repository commits alone)
1. Implement the executable three-role orchestrator, isolated patch workspaces, patch validation/application, repair loop, Supervisor integration, checkpoint recovery, heartbeat, and stop controls.
2. Install and register a trusted GitHub self-hosted runner on the development workstation if GitHub Actions is used as the remote start/status surface.
3. Install Unreal Engine and its matching C++ toolchain; create and source-control the actual Unreal project. The current repository contains an Unreal target README but no `.uproject` file.
4. Install and verify a suitable local Ollama model; no model availability is assumed.
5. Run the complete automated test suite and a real end-to-end test with a harmless sample task before unattended operation.

Until these prerequisites pass, the agents are specified but not activated. Do not report that unattended city construction is running.
