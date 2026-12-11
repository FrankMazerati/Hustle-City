# Hustle City World Intelligence Architecture

**Status:** Architecture and implementation contract. This documentation and its JSON Schemas are authored specifications; they do not claim that runtime code, a persistent memory service, Supabase tables, or autonomous NPC behavior is implemented.

## Purpose

Provide one reusable intelligence foundation for every Hustle City city, district, building, business, character, event, mission and player. City-specific content plugs into shared systems instead of requiring a new intelligence system for every city.

## Canonical principles

1. **One shared framework, many content packs.** Hustle City, Chicago, Washington, California, Florida and later cities use the same contracts with different authored data.
2. **Separate truth from knowledge.** Canonical world truth, NPC knowledge, player discoveries and production hypotheses are different records with different permissions.
3. **Bound every character's knowledge.** An NPC only knows what they witnessed, were told, found, inferred or were deliberately misled to believe.
4. **Preserve provenance.** Every knowledge claim records where it came from, how it was acquired, when, and its confidence/status.
5. **Player choices shape access.** Choices alter relationships, routes, contacts, invitations, willingness to speak and which clues become reachable. They do not rewrite canonical truth.
6. **Memory is hierarchical and linked.** World → city → district → building/business/location → character/relationship/event/story; player discovery is a separate player-scoped layer.
7. **Do not make NPCs omniscient.** A generative dialogue layer may express approved knowledge but may not invent canon, bypass access rules or reveal restricted secrets.
8. **Reuse systems; specialize content.** Frameworks are shared; names, voices, local histories, storylines and social conditions remain city-specific.
9. **No database assumptions.** JSON Schemas are contracts for content and runtime payloads. They are not a Supabase migration or proof of deployed persistence.
10. **Creator authority remains intact.** Existing canon is binding. Ordinary supporting cast and scene details may be developed within the approved creative boundary; major organization, district and landmark names or strategic changes require creator approval.

## Documents

- [System map and scope model](SYSTEM_MAP.md)
- [Data structures and entity contracts](DATA_STRUCTURES.md)
- [Knowledge, evidence and provenance](KNOWLEDGE_PROVENANCE.md)
- [NPC memory and relationships](NPC_MEMORY_AND_RELATIONSHIPS.md)
- [Player choices and discovery](PLAYER_DECISIONS_AND_DISCOVERY.md)
- [Rules and system interfaces](SYSTEM_RULES_AND_INTERFACES.md)
- [Events, story state and continuity](EVENTS_STORY_CONTINUITY.md)
- [Acceptance tests and implementation sequence](ACCEPTANCE_AND_IMPLEMENTATION.md)

## Machine-readable contracts

- [World/city/district/location scope](../../../schemas/world-scope.schema.json)
- [NPC profile and memory](../../../schemas/npc-memory.schema.json)
- [Relationship state](../../../schemas/relationship.schema.json)
- [Knowledge claim and provenance](../../../schemas/knowledge-claim.schema.json)
- [Player discovery record](../../../schemas/player-discovery.schema.json)

## Relationship to existing specifications

This architecture extends rather than replaces:
- `docs/story/PERSISTENT_WORLD_MEMORY_AND_AUTONOMOUS_STORY_ARCHITECT.md`
- `docs/story/NARRATIVE_DISCOVERY_AND_AMBIENT_INTELLIGENCE.md`
- `docs/story/HUSTLE_CITY_STORY_BIBLE.md`
- `docs/story/DISTRICT_STORYLINE_FRAMEWORK.md`
- `architecture/INTEGRATION_CONTRACTS.md`
- `database/DATA_MODEL.md`

The existing Story Architect document describes the intended persistent narrative capability. This architecture decomposes its memory, knowledge, relationship, decision and interface contracts so they can be implemented and tested incrementally.

## Implementation status

- **Authored here:** architecture documents and JSON Schemas.
- **Not established by this change:** runtime services, game-engine integration, Supabase tables, RLS policies, NPC behavior implementation, content authoring UI, autonomous scheduling, or production tests.
- **Next implementation gate:** inspect the existing repository code and database, map current entities to these contracts, then propose a non-destructive implementation plan. Do not apply database migrations or rewrite existing game systems from these documents alone.
