# IntelliSync — Legacy Package Queue Components

**Active Hustle City production authority:** `production/PRODUCTION_CONTRACT_V2.md`, `production/production_pipeline_v2.json`, and `intellisync/config/coordination.json`.

The active production model is Maximus coordinating 17 local agents: 12 specialists across Alpha/Beta/Charlie/Delta, SCRIBE, LENS, and three shared QA supervisors. QA-1, QA-2 and QA-3 independently review every package at every level and pass.

This directory contains earlier SQLite package/event queue components and experimental local worker code. They are not, by themselves, the active production dispatcher. Do not activate the historical Trinity/SAM three-role or four-role designs, the old grouped-QA assignments, or the provisional Ollama mapping.

## Current verified state

- The canonical 17-role roster and four-level production matrix are defined in `config/coordination.json`.
- Model assignments are intentionally blocked until each role has an exact verified model/endpoint and role smoke test. See `config/model_assignments.json`.
- Model inference is serialized at one request at a time unless hardware tests authorize a higher limit.
- The package gate requires all three QA approvals on the same revision, GitHub feature-branch publication/read-back, and real Unreal 5.9 validation evidence.
- Unreal validation remains pending when the external drive or editor is unavailable.
- Repository documentation/configuration does not prove the local agent runtime is active.

## Legacy components

The SQLite queue, station services, and older worker modules are retained as implementation material for review and possible adapter reuse. They must not be started as the production system until they are reconciled with the v2 contract, tested, and explicitly wired to Maximus. Do not use old sample commands or old QA maps as active assignments.

## Safety

No secrets in Git. No silent model substitution. No direct main-branch publication. No simulated QA or engine passes. Main merges, releases, deployments, credentials/permissions, destructive operations and major canon/scope changes remain creator-approval gated.
