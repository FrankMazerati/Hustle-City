# Events, Story State and Continuity

## Event record

An event is a time-bound occurrence with a stable ID, event type, in-world time, server time, location, participants, initiating cause, observed facts, outcomes, affected scopes, visibility, source and links to story/mission/relationship records.

Use append-only event history for consequential changes. Corrections or retcons create superseding records and explicit production notes; do not silently rewrite what players already experienced.

## Event categories

- World/city/district incidents.
- Business operations and disruptions.
- NPC routine, arrival, departure and social interaction.
- Player choice and committed action.
- Conversation, disclosure and discovery.
- Relationship change, promise, favor, debt or betrayal.
- Mission/story stage transition.
- Public broadcast, rumor or misinformation event.
- Production/QA event (kept out of the in-world event stream).

## Story state machine

Every story/mission arc defines:
- Stable arc ID and scope.
- Authored premise and canonical responsible party (restricted if needed).
- Stages and allowed transitions.
- Prerequisites and conditional branches.
- Player-visible objectives, if any.
- Choice IDs and consequence definitions.
- Business/district outcomes.
- Ambient discovery hooks, stored separately from mission completion.
- Unresolved threads and future eligibility.
- Version and approval status.

Invalid transitions are rejected. Completing a mission cannot silently mark an ambient mystery as solved.

## Six-card mission arc and five-card collections

Preserve the established distinction:
- Six-card character handoff story arc: Discover, Investigate, Choose, Execute, Business Outcome, District Outcome.
- Five-card building/venue collections: configured access or ownership reward.
These are different systems with different IDs, state machines and reward rules.

## Ambient story continuity

Ambient scenes are eligible from location, time, NPC presence, NPC knowledge, relationship, event state, player discovery history and player settings. Store encounter history to avoid repetition and to enable callbacks. A scene may be missed, interrupted or only partly heard; record only what the player actually encountered.

The city-to-city mystery handoff remains a narrative pacing rule: Hustle City's train mystery is resolved by arrival in Chicago; Chicago's mystery is resolved by arrival in Texas, where the next local mystery is underway. A city handoff does not grant every intelligence record or solve the global organizations.

## Canon protection and sensitive reveal gates

- Inner Circle and Ghost Network are the two active global organizations.
- Frank Maserati's global role is author-level truth and is not player-facing until the long-term reveal.
- Ghost Freight's exact larger purpose remains intentionally unknown. Do not fabricate or expose an explanation.
- The Ghost Network was identified by the creator as behind the Ghost Freight operation. Do not invent the precise chain of command, what every participant knew, or Frank's relationship to the network beyond established canon.
- No generated NPC, mission, rumor or journal entry may reveal restricted truth without an explicit authored reveal gate.

## Time model

Store real server time and in-world time separately. Schedules, NPC routines, venue opening times and event windows use in-world time. Audit and multiplayer ordering use server time. Define timezone and daylight-saving rules per city before implementing schedules.
