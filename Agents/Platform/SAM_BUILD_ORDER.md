# Sam's Implementation Assignment — Agent Platform

**Status:** Authorized implementation plan; this document is a task contract, not proof that runtime code has been built.

## Mission
Build the Hustle City Agent Platform in the existing repository and local Windows development environment. Do not use n8n. Keep one Master Agent named Sam, one separately running Agent Server, and a registry of specialist agents. The Agent Server must be model-provider agnostic and support local model endpoints first (LM Studio/Bionic-compatible OpenAI-style endpoints where configured), with cloud providers optional.

## Phase 0 — Discover and protect
1. Inspect the repository's existing agent folders, prompts, registries, IntelliSync, task/QA systems, scripts, Unreal project layout, and current Git branches.
2. Identify the existing Sam implementation and how it is launched, which model/runtime it uses, and which tools it can actually access.
3. Do not create duplicate registries or replace existing agent infrastructure. Map and extend what exists.
4. Create a feature branch for every implementation milestone. Never push directly to main.
5. Record findings, existing components reused, conflicts, and decisions in `Agents/Platform/IMPLEMENTATION_STATUS.md`.

## Phase 1 — Agent Server foundation
Implement a small local service with:
- Configurable bind address, default localhost only.
- Health/readiness endpoints.
- Explicit configuration file and environment-variable support.
- Provider adapter interface; model names and endpoints are configuration, never hardcoded.
- Agent registry loader and schema validation.
- Task lifecycle storage (SQLite is a reasonable default) with durable state and migrations.
- Structured logs, correlation IDs, bounded retries, timeouts, cancellation, and graceful shutdown.
- Authentication for local API calls where practical; never expose an unauthenticated service to the LAN by default.
- No secrets committed to Git; provide `.env.example` with placeholders only.

## Phase 2 — Agent runtime and factory
Implement agent execution from versioned role definitions. Each agent definition must specify:
- Stable ID, display name, purpose, system prompt, model profile, allowed tools, denied tools, read/write scopes, owned components, inputs, outputs, dependencies, and acceptance criteria.
- Model assignment must be changeable without rewriting prompts.
- The Agent Factory may create a proposed agent definition, validate it, run a sandbox test, and register it only after Sam/owner approval. It must not grant itself new permissions.

## Phase 3 — Coordination and shared knowledge
Implement:
- Task queue with queued/running/blocked/review/failed/accepted/cancelled states.
- Dependency graph and explicit handoff artifacts.
- Durable messages/events with sender, recipient, task ID, timestamp, correlation ID, and payload reference.
- Shared project knowledge as versioned repository documents; runtime task state and message indexes in SQLite.
- Agents can read approved outputs and interface contracts from predecessors.
- Agents cannot silently overwrite another agent's owned files. Cross-agent changes require a declared dependency or review.

## Phase 4 — Production pipeline
Support both sequential and parallel tasks. For a task chain, each stage receives the accepted deliverables and interface contract from its predecessors. A downstream task cannot start until required dependencies are accepted. Independent tasks may run in parallel.

## Phase 5 — QA and correction loop
QA must run independently and produce a machine-readable report containing task ID, tested commit, test commands, results, severity, file/component ownership, reproduction steps, and pass/fail decision.
- Failed work routes to the owning agent with the report and relevant artifacts.
- The owner fixes only its assigned component and resubmits.
- QA retests the correction.
- Downstream dependent tasks remain blocked until required upstream components pass.
- Enforce retry limits and escalate repeated failures to Sam and the owner.
- QA cannot approve its own implementation.

## Phase 6 — GitHub integration
Use a least-privilege GitHub integration. Each task works on a branch, records commits, and opens a PR. Sam reviews orchestration and scope; QA supplies evidence. Main-branch merge requires explicit policy checks and owner approval unless the owner later authorizes a safe automated merge policy. Preserve existing repository workflows and branch protections.

## Phase 7 — Initial agent roster
Create definitions for:
1. World Architect
2. City Architect
3. Environment Architect
4. Building Architect
5. Transportation Architect
6. Vehicle Architect
7. NPC Architect
8. Gameplay Architect
9. Asset Integration Architect
10. Animation Architect
11. Audio Architect
12. UI/UX Architect
13. Independent QA Architect

Sam remains the only master agent. Do not create multiple Sams.

## Phase 8 — Validation
Before declaring the platform operational:
- Unit-test registry/schema, task state transitions, dependency scheduling, message persistence, provider adapter, permission enforcement, and retry/cancellation behavior.
- Run a local end-to-end dry run with mock model responses and temporary test files.
- Run a configured local-model smoke test only after endpoint/model availability is confirmed.
- Test one intentionally failing task and verify it returns to the correct owner and passes after correction.
- Verify no secrets are logged or committed.
- Document exact start/stop commands, configuration, limitations, and recovery steps.

## Required deliverables
- Agent Server source code and tests.
- Agent registry and role definitions.
- Configuration examples without secrets.
- Local setup/run scripts suitable for Windows.
- API documentation and operational runbook.
- IMPLEMENTATION_STATUS.md with completed, pending, blocked, test evidence, and next action.
- A pull request targeting main; do not merge without required approval.

## Working rules
Do not invent local paths, model availability, credentials, or installed dependencies. Inspect first. Prefer the repository's current language/toolchain if suitable. If a key choice is unclear, document a recommendation and proceed with a reversible default. Do not alter Unreal game content as part of platform bootstrap except for a harmless test fixture. Do not claim an agent or server is running until it has actually been launched and health-checked.
