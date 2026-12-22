# Inter-Agent Communication Protocol

## Message envelope
Every durable message must include:
- `message_id`: unique ID
- `task_id`: associated task
- `correlation_id`: end-to-end workflow ID
- `from_agent` and `to_agent`
- `message_type`: handoff, question, status, blocker, defect, correction, approval, or escalation
- `created_at`: UTC timestamp
- `summary`: short human-readable intent
- `artifact_refs`: repository paths, commit SHA, PR URL, or local artifact IDs
- `requires_response`: boolean

## Handoff contract
A handoff is valid only when it includes:
1. Scope completed and scope not completed.
2. Accepted commit/branch and changed file list.
3. Interfaces, schemas, coordinate systems, units, and assumptions.
4. Dependencies and known limitations.
5. Test commands and results.
6. Acceptance criteria status.
7. Explicit next-agent recommendation.

## Task states
`queued -> ready -> running -> blocked | review | failed`
`review -> accepted | changes_requested`
`changes_requested -> queued` (assigned to the original owning agent)
`accepted` and `cancelled` are terminal unless Sam creates a new task.

## Coordination rules
- Agents read shared project specifications and accepted predecessor artifacts before work.
- Agents announce start, blockers, handoff, and completion.
- Agents do not treat another agent's unreviewed output as accepted.
- Questions and blockers route to the owning agent first, then Sam if unresolved.
- QA findings identify the responsible component owner and must include reproducible evidence.
- Sam arbitrates conflicting requirements and escalates owner decisions.
- Do not put credentials, tokens, or sensitive personal data in messages or Git.
