# SAM Knowledge Agent — System Design

Status: initial four-agent foundation specification. The Knowledge Agent is a persistent knowledge service, not merely a long prompt.

## Components
1. Source registry for canonical repository documents and original conversation sources.
2. Structured knowledge records for decisions, facts, proposals, rejected ideas, implementation facts and open questions.
3. Retrieval index across records and project documents.
4. Dependency graph for build prerequisites.
5. Package compiler producing Builder tasks and QA acceptance criteria.
6. Persistent agent message bus.
7. History ledger for provenance, revisions, supersession and conflicts.

The first executable service is scripts/sam_knowledge_agent.py, using Python standard library and SQLite. Local project-document retrieval does not require Ollama.

## Four-agent boundaries
- Knowledge: source retrieval, provenance, canon reconciliation, dependency analysis and package specification.
- Builder: actual code/data implementation; asks rather than guesses.
- Quality: independent tests, scoped repairs, retests and evidence.
- Supervisor: readiness, queue, assignments, integration and push.
Supervisor controls package sequencing. Knowledge controls specification accuracy. Creator retains final authority.

## Original conversation history — no export workflow
The creator explicitly rejects manual conversation exports. Required source titles are listed in HISTORICAL_CONVERSATION_REGISTER.json. The local runner and GitHub repository do not automatically access the ChatGPT conversation archive. Current prior-context retrieval exposes some facts, not complete verbatim transcripts. Therefore:
- Do not ask the creator to manually export chats.
- Register known conversation titles and ingestion state.
- Ingest originals only through an authorized conversation-history integration, if exposed.
- Preserve exact source IDs, timestamps, roles and message order.
- Never claim complete historical coverage while a required source is not ingested.
- Do not fabricate transcripts or message metadata.

## Initial recovered knowledge
KNOWLEDGE_SEED.md contains only currently accessible facts from project context and repository records. It is not the complete archive. Search the repository and source register before package creation. Distinguish established decisions from proposals and unresolved conflicts.

## Message protocol
Persistent messages contain message ID, sender, recipient, type, package ID, thread ID, JSON payload, status and timestamps. Status is pending, acknowledged, answered or closed. Readiness responses apply only to the current session and expire when a worker stops or its lease expires; a model saying "yes" is not proof of a live worker.

Handshake:
1. Supervisor asks Knowledge for readiness.
2. Knowledge responds ready or blocked with package and missing inputs.
3. Supervisor requests Builder and QA readiness.
4. Both respond independently.
5. Supervisor releases only when all are ready and prerequisites pass.
6. Knowledge gives the same specification to Builder and QA.
7. Clarifications and responses are persisted.

## Package lifecycle
draft → dependency_check → waiting_for_readiness → released → building → qa → repair → retest → supervisor_review → integrated.
Exception states: blocked, needs_creator, rejected, cancelled.

## Acceptance tests
Historical sources remain individually registered and visibly uningested until retrieved. Search returns provenance. Proposals cannot become canon in packages. Conflicts are flagged. Prerequisites and unresolved required decisions block release. Builder and QA receive identical requirements. Message history preserves sender, recipient, package, timestamp and status. Offline readiness expires. Implementation requires code and QA evidence.

## Current boundary
This foundation does not grant the local runner access to ChatGPT's private conversation archive. An authorized platform history connector is required for complete original transcript ingestion without manual exports. The existing sam_super_agent.py remains a three-worker runtime until Knowledge and message-bus integration are implemented and tested. Do not call the four-agent runtime active yet.
