# Archived: Legacy SAM Single-Agent Runtime Prototype

**Status:** Retired from active Hustle City production. Do not use this prototype or its commands to dispatch production work.

The active production architecture is Maximus coordinating the 17-agent workforce. The authoritative documents are:

- `production/PRODUCTION_CONTRACT_V2.md`
- `production/production_pipeline_v2.json`
- `intellisync/config/coordination.json`
- `intellisync/config/model_assignments.json`
- `agents/AGENT_PROMPTS.md`

The former SAM single-agent queue and three-role Builder/QA/Supervisor implementation are retained only in repository history or as inactive research material. They are not the active Hustle City dispatcher. Do not start the legacy runner, workflow, or worker roles.

All real production dispatch remains blocked until the 17 role-specific model assignments and endpoints are verified. The current model execution limit is one request at a time. All three shared QA supervisors must independently review every package. GitHub publication must use feature branches; Unreal validation requires actual engine evidence.
