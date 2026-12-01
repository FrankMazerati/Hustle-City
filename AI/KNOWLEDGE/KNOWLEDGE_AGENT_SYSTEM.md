# SAM Knowledge Subsystem — Project Memory and Retrieval

**Status:** Internal subsystem of the single Hustle City Super Agent, SAM. This is not a separate autonomous agent or project owner.

## Purpose

Provide SAM with a durable, local-first project knowledge store that preserves provenance, separates approved decisions from proposals, indexes canonical project documents, and retrieves task-relevant context before implementation.

## Components

1. Source registry for canonical repository documents and known original conversation sources.
2. Structured records for creator decisions, approved canon, proposals, rejected ideas, implementation facts, test evidence, conflicts and open questions.
3. Local SQLite document index and task-relevant retrieval.
4. Package manifests with prerequisites and QA acceptance criteria.
5. Persistent event/message records for internal stage handoffs where needed.
6. Provenance, revision, supersession and conflict history.

## Implemented behavior

The Python standard-library service is `scripts/sam_knowledge_agent.py`. It supports database initialization, indexing of selected project documents, keyword search, structured record storage, package manifests and persistent message records.

The SAM runner (`scripts/sam_super_agent.py`) refreshes the document index at session start and retrieves task-relevant approved knowledge before planning and building. Current retrieval uses transparent keyword matching; it is not an embedding/vector search system and must not be described as semantic retrieval.

The indexed document set is explicitly configured in the service. A retrieval result is supporting context, not automatic permission to change canon. SAM must continue to preserve source provenance and label uncertain or conflicting material.

## Original conversation history — no manual export workflow

The creator does not want to manually export conversation history. Known source titles and ingestion state are listed in `HISTORICAL_CONVERSATION_REGISTER.json`. The local runner and GitHub repository do not automatically access the ChatGPT conversation archive. Available prior-context retrieval exposes some facts, not complete verbatim transcripts. Therefore:

- Do not ask the creator to manually export chats.
- Keep known source titles and ingestion state visible.
- Ingest originals only through an authorized conversation-history integration, if one is exposed.
- Preserve exact source IDs, timestamps, roles and message order when available.
- Never claim complete historical coverage while required sources remain un-ingested.
- Never fabricate transcripts, source IDs or message metadata.

## Knowledge-state rules

- Creator-approved decisions and approved canon are authoritative.
- Proposals, hypotheses and open questions remain visibly non-canonical.
- Rejected and superseded decisions remain in history but must not be presented as current guidance.
- Conflicts must be surfaced instead of silently resolved by a model.
- Player beliefs, NPC knowledge, canonical truth and production hypotheses remain separate.
- Unresolved required decisions block implementation packages that depend on them.

## Internal stage coordination

The SQLite message records can support handoffs between SAM's internal knowledge, build, QA and release-review stages. They do not define separate autonomous agents, separate memories or separate decision authority. The creator remains the final authority.

## Acceptance checks

1. Task-specific retrieval returns relevant indexed document snippets.
2. Structured record search preserves approval state and source provenance.
3. Proposals cannot silently become canon.
4. Conflicts and unresolved required decisions remain visible.
5. Package prerequisites are checked before release.
6. Message/event history preserves source stage, destination stage, package, timestamp and status.
7. Missing original conversations remain visibly un-ingested; no transcript coverage is fabricated.

## Current limits and next steps

- Complete private conversation archive ingestion is not available without an authorized platform history connector.
- Current document retrieval is keyword-based; improve ranking and provenance filters before adding embeddings or an external vector service.
- The knowledge subsystem is local-first and does not require a cloud provider.
- A successful unit test does not prove that SAM is running on the creator's workstation.