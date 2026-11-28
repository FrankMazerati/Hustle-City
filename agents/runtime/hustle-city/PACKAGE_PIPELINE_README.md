# Two-worker package relay — Hustle City

This directory defines the upstream/downstream production workers coordinated by the Hustle City Super Agent.

- [Master project scope](../../../docs/PROJECT_SCOPE_MASTER.md)
- [Machine-readable package pipeline](../../../automation/HUSTLE_CITY_PACKAGE_PIPELINE.json)
- [Worker A — Gemini](WORKER_A_GEMINI.md)
- [Worker B — OpenRouter](WORKER_B_OPENROUTER.md)
- [Super Agent coordinator contract](SUPER_AGENT_COORDINATOR.md)
- [Existing runtime pilot](README.md)

## Important status

The scope, package order and worker contracts are documented on this branch. This does **not** mean the workers have been started, that API secrets are present, or that a successful package handoff has occurred. The existing pilot workflow still uses its earlier sequential/fallback relay and must be upgraded and tested before claiming the dedicated A/B pipeline is active.

## Operating rhythm

A prepares package N -> Super Agent/QA accepts A handoff -> B builds N -> A prepares N+1 while B builds N -> B completes N -> QA/integration accepts N -> B receives N+1. Initial pipeline depth is one package ahead. Main merges and major product decisions require creator approval.
