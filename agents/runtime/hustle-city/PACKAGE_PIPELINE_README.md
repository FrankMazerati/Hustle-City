# Two-worker package relay — Hustle City

This directory defines the upstream/downstream production workers coordinated by the Hustle City Super Agent.

- [Master project scope](../../../docs/PROJECT_SCOPE_MASTER.md)
- [Machine-readable package pipeline](../../../automation/HUSTLE_CITY_PACKAGE_PIPELINE.json)
- [Worker A — Gemini](WORKER_A_GEMINI.md)
- [Worker B — OpenRouter](WORKER_B_OPENROUTER.md)
- [Super Agent coordinator contract](SUPER_AGENT_COORDINATOR.md)
- [Existing runtime pilot](README.md)

## Important status

The scope, package order and worker contracts are documented on this branch. A manual GitHub Actions entry point is provided at Actions → Hustle City — two-worker package relay. Select A or B, a package ID and the correct accepted integration base. Worker B is blocked until the package ledger records an accepted A handoff and all prior B packages are integrated. This does **not** mean the workers have been started, that API secrets are present, or that a successful package handoff has occurred. The earlier six-role pilot remains a separate legacy workflow; use the new two-worker package relay for the A/B lane.

## Operating rhythm

A prepares package N -> Super Agent/QA accepts A handoff -> B builds N -> A prepares N+1 while B builds N -> B completes N -> QA/integration accepts N -> B receives N+1. Initial pipeline depth is one package ahead. Main merges and major product decisions require creator approval.


## Manual dispatch rules

1. Run Worker A for `HC-P00` from `main` first.
2. Review its draft PR, inspect the handoff, and have the Super Agent/independent QA update the ledger to `a_accepted` only after evidence passes.
3. Run Worker B for that package from the accepted A branch/integration ref. Worker B's preflight rejects an unaccepted handoff or out-of-order package.
4. Review B's draft PR and test evidence. Only after QA and integration acceptance should the Super Agent advance `next_b_package_index` and `last_integrated_package_index`.
5. Worker A may prepare the next package while B builds the current package, but A may not move more than one package ahead. Use an integration base containing all required accepted predecessor outputs.
6. Repository secrets required: `GEMINI_API_KEY` for A and `OPENROUTER_API_KEY` for B. Optional repository variables: `GEMINI_MODEL` and `OPENROUTER_MODEL`. The workflow does not expose or validate secret values until a run occurs.

The workflow creates an isolated branch and draft PR. It does not merge to main, deploy services, provision a backend, or guarantee Unreal Editor validation.
