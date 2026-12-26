# Archived: Legacy Overlapping Workforce Specification

This specification is retired and is not an active Hustle City workforce or scheduling authority. It contains older QA group assignments and coordinator assumptions that are superseded.

Use these active sources instead:
- `production/PRODUCTION_CONTRACT_V2.md`
- `production/production_pipeline_v2.json`
- `intellisync/config/coordination.json`
- `intellisync/config/model_assignments.json`

The current structure is Maximus coordinating 17 local agents: 12 production specialists in four levels of three, SCRIBE, LENS, and three shared QA supervisors. QA-1, QA-2 and QA-3 each independently review every package at every level and pass. All three must approve the same revision.

The current build cycle has Build 1, Build 2 and Build 3 per level. Progression is gated by all three QA decisions, GitHub feature-branch publication/read-back and actual Unreal 5.9 validation. Model dispatch remains blocked until all role-specific model routes are verified; model inference remains serialized at one request at a time.

Do not activate the old station roster, grouped QA assignments, or historical scheduler from this document.
