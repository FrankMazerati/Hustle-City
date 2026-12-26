# Hustle City Production Assembly Line — Maximus / 17-Agent Model

**Authority:** Creator-approved production structure. This document supersedes prior Trinity, SAM three-role, four-role, and grouped-QA assembly-line instructions for active Hustle City production.

## 1. Workforce and command

Maximus is the local Hustle City coordinator/orchestrator. ChatGPT is the external coordinator and works with the creator; it is not counted as a local worker. The local workforce is exactly 17 agents:

- **12 production specialists**, arranged in four sequential levels of three: Alpha, Beta, Charlie, Delta.
- **SCRIBE**, Story Director, and **LENS**, Cinematic Camera Director. They are cross-cutting creative specialists and are not counted among the 12 production stations.
- **QA-1, QA-2, QA-3**, three shared independent quality supervisors. All three review every production package at every level and every build pass. They are not divided into permanent groups of four.

### Production levels

| Level | Agent 1 | Agent 2 | Agent 3 |
|---|---|---|---|
| Alpha | P01-GEOGRAPHY | P02-CITY-PLAN | P03-DISTRICTS |
| Beta | P04-ARCHITECTURE | P05-INTERIORS | P06-TRANSIT |
| Charlie | P07-VEHICLES | P08-CHARACTERS | P09-NPC-NAV |
| Delta | P10-GAMEPLAY | P11-ONBOARDING | P12-UNREAL-INTEGRATION |

SCRIBE and LENS contribute narrative and cinematic packages across all applicable levels. Their work receives independent review by QA supervisors coordinated by Maximus/ChatGPT; neither creative lead may approve their own work.

## 2. Build cadence and gates

Each level completes three sequential build passes: Build 1, Build 2, Build 3. Each pass contains one bounded package from each of that level's three specialists.

For each package:

1. Maximus assigns the package to its named owner with stable task/package ID, revision, source context, dependencies, exact output paths, acceptance criteria, and QA checklist.
2. The owner produces a versioned package using the canonical package envelope and publishes the artifact for review.
3. **QA-1, QA-2, and QA-3 each independently inspect the same exact revision.** All three decisions and evidence are required. No shared/group shortcut and no self-approval.
4. If any QA reviewer rejects or blocks the package, it returns to its original owner for correction. The owner increments the revision and resubmits. All three QA reviewers inspect the new exact revision. Prior approvals do not carry over.
5. Only after all three QA approvals does the package become eligible for publication to its dedicated GitHub feature branch. A feature-branch push is not a merge to main.
6. The published commit is checked against the approved manifest and exact QA-reviewed revision. Publication evidence records repository, branch, commit SHA, file list, and read-back.
7. The exact published revision is staged into the existing Unreal 5.9 project using the allowlisted staging process. Engine validation requires actual host evidence for import, compile, map load, automation, and visual checks. When the external drive/engine is unavailable, this gate remains PENDING; never simulate a real pass.
8. A package is complete only when QA-1/2/3 pass, GitHub publication/read-back pass, and Unreal validation passes or an explicitly authorized non-engine artifact is marked not-applicable with reason and approval.

A package failing GitHub publication or Unreal validation returns to its owner for correction and repeats all required downstream gates against the new revision.

## 3. Pass and level progression

- Build 2 for a level unlocks only after all three Build 1 packages in that level have passed all three QA reviews, feature-branch publication/read-back, and required Unreal validation.
- Build 3 unlocks only after all three Build 2 packages pass those same gates.
- The next level unlocks only after all three Build 3 packages pass those same gates.
- A package failure blocks its dependent progression, not unrelated safe work. Maximus may continue independent work that does not consume unapproved outputs.
- No next-level work may silently use a failed, stale, simulated, or unapproved upstream artifact.

This is a three-across, four-down production matrix. It is not the retired three-worker Builder → QA → Supervisor pipeline, nor a three-role wave.

## 4. Canonical package envelope

Every agent submission must include:

- schema_version, project, package_id, task_id, level_id, pass_number, revision;
- agent_id, agent_role, qa_reviewers (QA-1/QA-2/QA-3), source/base commit;
- branch, artifact_type, status, approval_status;
- goal, summary, context_refs, inputs, dependencies, constraints;
- changed_files with exact repository-relative paths and purpose;
- deliverables and evidence (commands, outputs, screenshots/log references where relevant);
- acceptance_criteria and per-criterion result;
- assumptions, unresolved_questions, risks, license/provenance;
- handoff_to, correction_of (when rework), and created_at.

Use the machine-readable contract in `production/production_pipeline_v2.json` as the schema authority. Never label a package QA_APPROVED until all three independent decisions are recorded for the same revision.

## 5. GitHub and release rules

- Work on a task-specific feature branch. Never push directly to main as part of ordinary package publication.
- A package's publication manifest must identify the exact QA-approved revision and exact commit SHA.
- GitHub publication is not QA, integration, Unreal validation, or release approval.
- Do not merge to main, publish a release, deploy, change credentials/permissions, spend money, or perform destructive operations without the required creator approval.
- Never commit secrets, local databases, credentials, generated caches, or unapproved binary assets.
- Preserve existing repository history; obsolete workflow instructions may be archived or removed from active paths, but historical evidence is not rewritten.

## 6. Model execution and activation

All 17 role IDs must have verified role-specific model routes before dispatch. Do not infer assignments from old Ollama model maps, old aliases, or the existence of a downloaded model. A model route is usable only after its exact model identifier, server, context capability, output quality, and role smoke test are verified.

Current runtime constraint: model requests are serialized behind one global model lock unless a later measured resource test authorizes more concurrency. Three QA reviewers are three distinct review roles and must use independent agent contexts; they do not imply three simultaneous model inferences. No agent dispatch is permitted while its model assignment is unverified.

## 7. Authority and reporting

The creator retains final authority over canon, creative direction, major scope, irreversible actions, main-branch merges, releases, deployments, secrets and permissions. Maximus coordinates local execution, assignments, state, handoffs and status. ChatGPT coordinates externally, audits evidence and escalates decisions to the creator.

Report states precisely: SPECIFIED, IMPLEMENTED_UNTESTED, TESTED, ACTIVE, BLOCKED. A prompt, config entry, downloaded model, GitHub commit, or simulated test does not prove a live agent or production run.
