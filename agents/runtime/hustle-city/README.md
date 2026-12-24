# Hustle City runtime — Maximus-coordinated parallel workforce

**Current architecture target:** one persistent coordinator named **Maximus**, with a rolling production pipeline of up to three builders and three independent QA workers. Worker identities are reusable role profiles; models are routed execution backends, not separate sources of authority.

## Authoritative documents

- [Maximus workforce, parallel production and memory standard](../../../docs/architecture/MAXIMUS_HUSTLE_CITY_WORKFORCE_STANDARD.md)
- [Legacy SAM runtime and memory specification](../../../docs/implementation/SAM_SINGLE_AGENT_RUNTIME_AND_MEMORY_SPEC.md) — retained for domain-memory requirements and historical context; not the active runtime design.
- [Hustle City master context](../../../AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md)

## Current implementation status

- Existing SQLite-backed IntelliSync package/event components are candidates for reuse, subject to audit and tests.
- Historical 17-role, six-role and two-provider relay implementations are not the active architecture.
- The former manual SAM GitHub Actions workflow is a legacy one-task hosted experiment, not the Maximus production workforce.
- The three-builder / three-QA pipeline and STM/MTM/LTM memory lifecycle are target capabilities, not yet verified as running.
- No autonomous parallel worker pool is currently verified as active.
- The canonical workforce configuration is `intellisync/config/maximus_workforce.json`; its scheduler remains disabled until activation gates pass.

## Operating principles

- Maximus plans, assigns, routes, monitors and integrates.
- Up to three builders work in isolated package scopes; up to three independent QA workers inspect separate deliverables.
- The scheduler starts at one concurrent model call and scales only after measured resource tests.
- Each role has short-term, mid-term and long-term memory, with controlled shared access to approved project canon.
- No worker writes the same file as another worker concurrently.
- Workers do not push to `main`, merge, release, deploy, incur paid usage or change major canon without creator approval.
- Supabase is optional shared persistence. Do not connect or mutate a project until its identity and active status are verified.

## Legacy material

Older prompts, role catalogs, Ollama assignments, pilots and relay workflows are retained for audit/history. Their presence does not mean those agents are active or that their settings are valid for the current local model gateway. Do not activate them as a competing scheduler.

## Activation rule

Keep the scheduler disabled until runtime reconciliation, provider verification, resource brokering, STM/MTM/LTM persistence, isolated package workspaces, independent QA, recovery, secret redaction, automated tests and a target-laptop end-to-end load test pass. Continuous unattended execution requires explicit creator approval.
