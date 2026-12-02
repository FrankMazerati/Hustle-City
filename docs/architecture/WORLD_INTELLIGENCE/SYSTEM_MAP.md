# System Map and Memory Scopes

## 1. Logical system map

```text
Canonical World Memory
  └── City Memory
      └── District Memory
          └── Building / Business / Location Memory

Character Identity & Memory ── Relationship Memory
             │                         │
             └──── Knowledge Access ────┘
                         │
             Story / Mission / Event State
                         │
              Context & Dialogue Resolver
                         │
                 Player-facing Scene
                         │
             Player Discovery / Afterplay Library

Production Memory & QA observe authored/generated content,
but never become in-world knowledge automatically.
```

## 2. Required scopes

| Scope | Stores | Does not own |
|---|---|---|
| World | Global canon, world rules, organization structure, cross-city timeline | Individual NPC beliefs |
| City | City identity, history, economy, power structure, city arcs | Other cities' local facts |
| District | District identity, leadership, businesses, local conflicts and consequences | Citywide canon |
| Building/business/location | Purpose, ownership, staff, operations, rooms, access, schedules, incidents, visitors, secrets and history | Whole-district truth |
| Character | Identity, goals, routine, voice, memories, beliefs, knowledge and secrets | Facts never learned |
| Relationship | Directed connection between two entities, history, dimensions and boundaries | Global reputation by itself |
| Event/timeline | What happened, when, where, participants, causes and consequences | Whether a specific NPC knows it |
| Story/mission | Authored premise, branches, prerequisites, stage, consequences and unresolved threads | Player knowledge unless discovered |
| Player discovery | What this player encountered, source, confidence, evidence and theories | Canonical truth |
| Production | Content versions, dependencies, approvals, QA and rejected proposals | In-world events or NPC memory |

## 3. Scope identity and links

Every record has a stable immutable `id`, a `scope_type`, a `scope_id`, schema version, created/updated timestamps, source/provenance and status. References use IDs, not display names. Renaming a character or venue must not break links.

A scene resolver loads only the context path needed for that scene: world rules, active city, district, exact location, present characters, relevant relationships, current events/story state, and only the player's relevant discovered knowledge. Never load or expose all secrets by default.

## 4. Inheritance and conflict

- Child scopes inherit applicable parent constraints; they do not silently overwrite them.
- Local content can add detail but cannot redefine higher-level canon.
- A character belief can conflict with canon without changing canon.
- A player theory can be wrong without changing canon or NPC beliefs.
- Conflicting claims remain separate and are linked as contradictions; do not auto-average them into truth.
- Corrections create a new version or superseding record. Preserve provenance and audit history.

## 5. Shared vs player-specific state

Shared world state includes canonical events, authored locations, NPC facts, public schedules and approved world changes. Player-specific state includes choices, relationships, witnessed events, conversations, discovered clues, journal notes and personal access. Multiplayer-visible state must be deliberately classified; private discoveries and relationship details are not broadcast by default.
