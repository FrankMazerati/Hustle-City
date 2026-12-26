# Hustle City Agent Communication Protocol

## Authority and roster

Maximus is the local coordinator/orchestrator for the Hustle City workforce. ChatGPT is the external coordinator and works with the creator. The local workforce contains 17 agents: P01–P12, SCRIBE, LENS, and QA-1/QA-2/QA-3.

The 12 production specialists are arranged in four levels of three (Alpha, Beta, Charlie, Delta). SCRIBE and LENS are cross-cutting creative specialists. QA-1, QA-2 and QA-3 are shared reviewers: all three independently review every package at every level and pass. They are not assigned exclusive groups of four.

## Open communication, bounded authority

Any agent may contact any other agent, Maximus, any QA reviewer, or ChatGPT when needed to resolve dependencies, clarify interfaces, request review, share progress, or raise risks. QA ownership never restricts communication. Agents may not take over another agent's deliverable, alter approved canon, or grant themselves permissions.

Maximus maintains assignments, package states, dependencies, queues, review workload, and escalation. The creator retains final authority over canon, major scope, creative direction, irreversible actions, protected credentials/permissions, main merges and releases.

## Required channels

- **Team feed:** shared progress, blockers and announcements affecting multiple roles.
- **Direct messages:** task-specific coordination between any two agents.
- **Command feed:** Maximus, ChatGPT and QA supervisors coordinate workload, disputes, quality trends and escalations.
- **Package handoff:** immutable artifact revision, task ID, branch/commit, evidence and explicit requested decision.

The runtime must persist message IDs, sender/recipients, timestamps, delivery status, task/package linkage and durable decisions. A repository document or decision record—not chat alone—is the source of truth for accepted decisions.

## Message envelope

When relevant, include sender, recipient(s), task_id, package_id, revision, subject, message, linked paths/commit, priority, requested action, and due time. Keep messages concise and actionable. Notify affected agents, not the entire workforce for isolated issues.

## QA and handoff communication

1. The package owner submits a versioned artifact and acceptance evidence.
2. QA-1, QA-2 and QA-3 each receive the same immutable revision for independent review.
3. Each reviewer returns PASS, FAIL or BLOCKED with criterion-level evidence and findings.
4. All three PASS decisions are required. A single FAIL returns the package to its original owner. BLOCKED remains blocked until the missing dependency/evidence is resolved.
5. The owner increments revision and resubmits. All three reviewers inspect the new revision; approvals never carry forward from an earlier revision.
6. Maximus checks completeness and coordinates the GitHub publication and Unreal validation gates. QA reviewers do not approve their own work.
7. Cross-discipline reviews may be requested in addition to the three mandatory QA approvals.

SCRIBE and LENS deliverables also require independent review coordinated by Maximus/ChatGPT. They cannot self-approve.

## Decisions and conflicts

Agents may propose changes freely. Changes to shared interfaces, coordinate systems, scale, schemas, file formats, asset standards or event contracts require an impact note, affected-agent review, QA evidence and authorized approval before becoming canonical. Maximus resolves operational conflicts; ChatGPT coordinates escalations; the creator decides product/canon matters.

## Security

Use least privilege and task-scoped write paths. Never place credentials, tokens, private player data or local secrets in messages or repository artifacts. Do not claim a test, build, publication, engine validation or agent activation without verifiable evidence.
