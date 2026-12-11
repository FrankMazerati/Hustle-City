# Data Structures and Entity Contracts

## Contract conventions

- IDs are stable opaque identifiers (for example `npc.hc.bella_rose`); never derive identity from mutable display names.
- Timestamps are ISO-8601 UTC values. In-world time is stored separately from server time.
- Enumerations are controlled vocabularies. Unknown values are rejected or quarantined, not silently mapped.
- Optional fields may be absent; required fields may not be null.
- Every authored/runtime record carries `schema_version`.
- Content records and live runtime state are separate. Do not store transient animation, pathfinding or frame-by-frame state in narrative memory.
- Store secrets in restricted records with explicit access policy, not in player-readable summaries.

## Core entity contracts

### World / city / district / location
Identity, parent scope, type, approved name, summary, tags, canonical facts, active state, timeline references, access policy, revision and provenance. Every significant building/business/location gets its own record, even when it belongs to a district.

### NPC
Identity and aliases; city/home scope; role/occupation; biography; personality and voice; goals; fears; loyalties; routine and schedule; affiliations; relationships; secrets; current state; knowledge claim IDs; memory-event IDs; disclosure policy; content version. Avoid inferring sensitive real-world traits; characters are fictional.

### Memory event
An append-only record of an NPC's experience or learned information: actor, event, time, location, what was perceived, source, interpretation, emotional salience, retention class, and links to claims. An event can be remembered imperfectly; it does not automatically become a verified fact.

### Relationship
Directed pairwise relationship. Keep trust, respect, familiarity, fear, debt/obligation, loyalty, conflict and willingness-to-disclose as separate dimensions. Each dimension has bounded values, update reason and history. Do not compress all dimensions into one score.

### Knowledge claim
A claim has subject/predicate/object or a concise proposition, claim type, source, acquisition method, timestamp, confidence, reliability assessment, visibility, secrecy, corroboration and contradiction links, plus status. Claims can be true, false, incomplete, disputed or unknown; provenance remains immutable.

### Player discovery
A player-scoped record of an encountered claim/evidence item, source, encounter method, time, current status, confidence as presented to the player, notes/theory, shareability and related discoveries. The player record is not a copy of canonical truth.

### Story / mission / event
Stable ID, scope, premise, participants, prerequisites, state machine, branches, choice records, state-change commands, consequences, unresolved hooks, schedule and version. Mission resolution and ambient discovery are separate outputs.

## Suggested state vocabularies

- Record lifecycle: `draft`, `review`, `approved`, `active`, `suspended`, `retired`.
- Claim status: `unverified`, `corroborated`, `disputed`, `disproven`, `confirmed`.
- Acquisition: `witnessed`, `direct_told`, `document`, `physical_evidence`, `secondhand`, `rumor`, `inference`, `deception`, `public_source`.
- Memory type: `episodic`, `semantic`, `procedural`, `emotional`, `social`.
- Access: `public`, `situational`, `relationship_gated`, `role_gated`, `private`, `restricted_author`.

## Data integrity rules

1. References must resolve to an existing entity or be marked as an unresolved authoring reference.
2. Do not delete historical claims when corrected; supersede and preserve audit provenance.
3. Do not convert an NPC's belief into canonical truth.
4. Do not convert a rumor into confirmed information solely because it was repeated.
5. Record the reason and source for every consequential memory, relationship or knowledge-state change.
6. Do not duplicate player discoveries when the same clue is encountered again; add another encounter/source observation.
7. Do not put credentials, private player contact details or secrets in content records.
8. Use explicit visibility and access controls for author-only and player-private information.
