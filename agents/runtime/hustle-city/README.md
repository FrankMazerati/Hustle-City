# Hustle City runtime — SAM single-agent direction

**Current target:** one persistent Hustle City Super Agent named **SAM**. This directory contains historical pilot and relay material; it is not evidence that SAM is running.

## Authoritative documents

- [SAM single-agent runtime and memory specification](../../../docs/implementation/SAM_SINGLE_AGENT_RUNTIME_AND_MEMORY_SPEC.md)
- [SAM master coordinator instructions](SUPER_AGENT_COORDINATOR.md)
- [Hustle City master context](../../../AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md)

## Current status

- The single-SAM direction is approved.
- The SAM memory/runtime architecture is specified.
- The SQLite-backed IntelliSync package/event runtime and older Ollama worker code exist, but require audit and refactoring before they can serve as SAM's runtime.
- The old 17-role workforce, six-role pilot, and Gemini Worker A / OpenRouter Worker B relay are legacy designs. Do not activate them as the Hustle City production architecture.
- No autonomous SAM process is currently verified as running.

## Provider credentials

GitHub Actions workflows can receive repository secrets only when a workflow explicitly maps them into environment variables. The local laptop runtime will need its own secure environment configuration. Keep `GEMINI_API_KEY` and `OPENROUTER_API_KEY` out of Git, prompts, logs, generated memory, and chat messages. Never print or commit secret values.

Gemini and OpenRouter are optional provider backends for the single SAM process—not separate agents. Local Ollama remains the preferred default when the target device has a verified capable model. Paid usage requires explicit creator approval.

## Legacy workflows

The following workflow files and package instructions are historical prototypes and must not be dispatched as a substitute for SAM:

- `.github/workflows/hustle-city-agent-pilot.yml`
- `.github/workflows/hustle-city-package-relay.yml`
- `PACKAGE_PIPELINE_README.md`
- `WORKER_A_GEMINI.md`
- `WORKER_B_OPENROUTER.md`

They should be reviewed and disabled or archived during the runtime consolidation phase. Do not assume their presence means credentials are configured, provider calls succeed, or autonomous execution is active.

## Activation rule

SAM must remain in manual/task-driven development mode until the runtime, memory read/write paths, provider adapters, single-instance lock, checkpoints, stop/status controls, tests, secret redaction, and target-laptop smoke test pass. Continuous autonomous operation requires a separate explicit creator approval.