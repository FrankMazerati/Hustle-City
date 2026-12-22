# Sam Assignment — Prepare and Activate the Hustle City Agent Server

**Task ID:** HC-SAM-AGENT-SERVER-001  
**Priority:** Critical infrastructure  
**Owner:** Sam (Master Super Agent)  
**Approval:** Creator approval required before activation or consequential changes.

## Objective
Prepare the existing Windows ZBook self-hosted runner and local model services to host Sam and the 12 named Hustle City specialists. Use `Agents/Platform/MODEL_ASSIGNMENT_AND_SERVER_PLAN.md` and `Agents/Platform/agent-model-routing.json` as the proposed baseline.

## Required work packages
1. Audit existing SAM runtime and GitHub Actions runner setup. Reconcile the current single-model three-loop runner with the named specialist roster. Do not create a competing second orchestrator.
2. Implement named-agent routing and provider adapters for Ollama and LM Studio, respecting their different APIs.
3. Add resource-aware model loading, one-heavy-model-at-a-time scheduling, concurrency locks, queueing, timeouts, retry limits and checkpoint recovery.
4. Implement scoped tools/path permissions for every specialist. Lockdown must independently inspect and test, not self-certify.
5. Add health-check and model inventory commands; verify all model identifiers and live inference on the ZBook.
6. Register/verify the self-hosted GitHub runner with label `hustle-city` and configure it to run under the Windows account with repository, Git, Ollama and LM Studio access.
7. Run tests and a controlled smoke workflow: Sam → one specialist → Lockdown → Sam. Save logs and a clear activation report.

## Model assignments
Follow `agent-model-routing.json`. Do not change assignments without documenting measured performance and reporting to the creator. Do not load Qwen 27B and Gemma 26B together. Keep paid/cloud providers disabled.

## Acceptance criteria
- All 13 identities (Sam + 12 specialists) resolve from the registry.
- Every role maps to a known profile and has scoped permissions.
- All active model endpoints and model IDs are verified on the actual workstation.
- Model router tests pass, including unavailable model, contention, retry and permission-denial cases.
- A complete smoke cycle is evidenced by logs and test output.
- Runner is online/idle and restart behavior is documented.
- No secrets are committed; no agent has direct main-branch merge permission.
- No Unreal build capability is claimed until a source-controlled .uproject and required toolchain are verified.

## Stop conditions
If the ZBook is offline, model missing, context/RAM unsafe, runner registration requires interactive credentials, or a required permission is unavailable, stop that activation step and report the exact blocker. Do not fabricate success, bypass the owner, or fall back to paid/cloud inference.
