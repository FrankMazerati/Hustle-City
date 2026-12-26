# Hustle City AI Runtime Plan — Superseded Reference

This file's former six-role pilot and provider-relay instructions are retired. They are not the active production runtime and must not be used to dispatch agents.

## Active authority

- `production/PRODUCTION_CONTRACT_V2.md`
- `production/production_pipeline_v2.json`
- `intellisync/config/coordination.json`
- `intellisync/config/model_assignments.json`
- `agents/AGENT_PROMPTS.md`

## Active architecture

Maximus is the local coordinator/orchestrator. ChatGPT is the external coordinator. The local workforce is 17 agents: 12 specialists across Alpha, Beta, Charlie and Delta; SCRIBE; LENS; and QA-1/QA-2/QA-3. All three QA reviewers independently inspect every package on the same revision.

Every level runs Build 1, Build 2 and Build 3. Package progression requires all three QA approvals, feature-branch publication/read-back, and real Unreal 5.9 validation. No direct main push is part of ordinary package publication.

## Model and runtime gates

All 17 roles must have exact, verified model routes and role smoke tests before dispatch. Do not reuse legacy model maps, provider relays or silent fallbacks. The current verified model inference limit is one request at a time. Higher concurrency requires measured hardware and reliability tests.

The existence of a workflow, prompt, model download, repository commit or local service does not prove an agent is active. Report specified, implemented, tested, active and blocked states accurately.

## Safety

No paid/cloud provider fallback, provider credential, deployment, external communication, destructive operation or permissions change without explicit creator authorization. Keep secrets outside Git. Preserve separate project databases and repositories.
