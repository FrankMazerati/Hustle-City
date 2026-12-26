# Hustle City Production Package Format — GitHub Smoke Test

> **Classification:** TEST FIXTURE ONLY — NOT PRODUCTION CONTENT  
> **Purpose:** Verify that the current package envelope can be committed to a dedicated GitHub feature branch and fetched back without changing `main`.  
> **Execution date:** 2026-12-26

## Package identity

```yaml
schema_version: "2.0"
test_id: "HC-GITHUB-PACKAGE-SMOKE-20261226"
project: "Hustle City"
level_id: "ALPHA"
pass_number: 1
package_id: "ALPHA-P01-GEOGRAPHY-B1-SMOKE"
revision: 1
agent_id: "P01-GEOGRAPHY"
agent_role: "World Geography & Environment Foundation"
qa_owner: "QA-1"
branch: "test/production-package-format-2026-12-26"
base_branch: "main"
artifact_type: "documentation_test_fixture"
approval_status: "NOT_APPROVED"
package_status: "FORMAT_TEST_ONLY"
```

## Task envelope

```yaml
task_id: "HC-GITHUB-PACKAGE-SMOKE-20261226"
requester: "ChatGPT"
owner: "P01-GEOGRAPHY"
qa_owner: "QA-1"
goal: "Demonstrate the canonical package metadata and handoff shape."
context_refs:
  - "README.md"
  - "agents/COMMUNICATION_PROTOCOL.md"
  - "planning/OPENING_SEQUENCE_AGENT_ASSIGNMENTS.md"
inputs:
  - "Creator-approved Hustle City canon"
constraints:
  - "Do not invent or alter approved canon."
  - "Do not claim this fixture is a real agent deliverable."
  - "Do not merge to main."
deliverables:
  - "production-tests/2026-12-26-package-format-smoke-test.md"
acceptance_criteria:
  - "Package identity is stable and versioned."
  - "Owner and QA owner are explicit."
  - "Acceptance evidence and review states are explicit."
  - "GitHub branch and commit can be independently verified."
  - "No false QA or Unreal approval is recorded."
risk: "low"
approval_required: "none"
status: "format_test_only"
```

## Deliverable record

- **Summary:** This file is a deliberately small text fixture used to exercise the GitHub package publication path.
- **Content scope:** Metadata and handoff format only. It does not define new world geography or modify game canon.
- **Files changed:** This single Markdown file.
- **Evidence:** GitHub commit SHA and read-back verification are recorded in the test report outside this fixture.
- **Known limitations:** No local production agent generated this file. No QA agent reviewed it. No Unreal project, engine import, compile, map-load, automation, or visual validation was performed.

## QA review record

| Reviewer | Assigned scope | Decision | Evidence |
|---|---|---|---|
| QA-1 | P01–P04 | NOT_RUN | No live QA agent dispatch |
| QA-2 | P05–P08 | NOT_RUN | No live QA agent dispatch |
| QA-3 | P09–P12 | NOT_RUN | No live QA agent dispatch |

SCRIBE and LENS independent reviews: **NOT_RUN**.

## Publication and engine gates

| Gate | State | Meaning |
|---|---|---|
| Package format | TEST_FIXTURE_CREATED | Envelope shape is represented |
| GitHub feature branch | PENDING | Must be confirmed by GitHub read-back |
| QA approval | NOT_APPROVED | No reviewer has evaluated this fixture |
| Unreal staging | NOT_RUN | External drive is unavailable |
| Unreal validation | NOT_RUN | Engine gate remains closed |
| Merge to main | PROHIBITED | This smoke test must remain isolated |

## Handoff rule

A real production agent must submit its own bounded deliverable using this envelope, with exact file paths, revision, evidence, dependencies, acceptance criteria, and status. The assigned QA supervisor must review the actual artifact and record a decision against that exact revision. Only a QA-approved production package may proceed to the publication/staging gates. A GitHub push alone is not QA approval or engine validation.
