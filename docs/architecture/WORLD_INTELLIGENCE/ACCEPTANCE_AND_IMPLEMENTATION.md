# Acceptance Tests and Implementation Sequence

## Current scope

The architecture package defines specifications and JSON Schemas. It does not implement runtime code or database storage. Implementation must begin with a read-only inventory of existing game source, content, database schema, RLS and runtime interfaces. Reuse existing components; do not duplicate them.

## Minimum acceptance tests

### Knowledge boundaries
1. NPC A witnesses an event; absent NPC B does not know it.
2. NPC B hears it from A; B's source is second-hand, not first-hand.
3. NPC C hears a rumor derived from A; repeating it through multiple intermediaries does not count as independent corroboration.
4. A confident but unreliable source remains low reliability.
5. An NPC who knows a fact but is unwilling to disclose it does not leak it through dialogue.
6. A generated response cannot introduce a claim absent from the authorized knowledge package.

### Player discovery
7. A backend clue not encountered by the player is absent from the Afterplay Library.
8. Hearing a partial conversation records only the heard fragment.
9. Re-encountering the same clue adds an encounter/source observation without duplicating the discovery.
10. A player theory remains labeled as a theory and never updates canon.
11. Two players may discover different routes while canonical world facts remain stable.

### Relationships and choices
12. Trust, respect, familiarity, fear, loyalty, debt and conflict can change independently.
13. Every consequential change has a trigger event, reason and audit record.
14. A broken promise remains remembered until explicitly resolved.
15. A high trust score does not bypass a secret-specific access gate.
16. An unavailable choice cannot be recorded as selected.

### Continuity and safety
17. Invalid story-state transitions are rejected.
18. Mission completion does not automatically solve ambient mysteries.
19. The six-card mission arc and five-card collection state machines remain separate.
20. Frank's author-level role and the intentionally unknown Ghost Freight purpose are not leaked before an authored reveal gate.
21. Privacy/block settings prevent unwanted approaches and disclosures.
22. Replayed events do not duplicate memories, discoveries or consequences.

## Recommended implementation sequence

**Phase 0 — Inventory (read-only):** inspect current repository source, engine project state, database tables/columns/constraints/RLS/functions, and existing agent/runtime interfaces. Produce a mapping: existing / partial / missing / conflicting.

**Phase 1 — Contract validation:** validate all JSON Schemas, add fixture records for one world, city, district, building, three NPCs, relationships, knowledge claims and one player discovery. No live DB writes.

**Phase 2 — Pure domain logic:** implement deterministic functions for knowledge acquisition, disclosure eligibility, relationship updates, event ingestion, choice consequences and idempotent discovery. Add unit tests for acceptance criteria.

**Phase 3 — Persistence adapter:** only after reviewing the actual existing database and getting creator approval for a concrete migration, map contracts to tables. Preserve RLS and server-authoritative writes. Do not create a schema based solely on this proposal.

**Phase 4 — Engine integration:** connect Unreal systems through explicit interfaces; keep narrative data separate from transient actor/animation state. Add test scenes.

**Phase 5 — Content pilot:** test a small station-worker group and one location before populating the full supporting cast. Verify multiple player paths and no information leaks.

**Phase 6 — Scale-out:** reuse the same framework across all twelve Hustle City districts and later cities; measure retrieval cost, memory growth, repetition and continuity.

## Release gate

Do not label the World Intelligence Architecture “implemented” until schema validation, unit tests, integration tests and a real engine/runtime test have passed. Documentation-only work is marked **documented**, not implemented.
