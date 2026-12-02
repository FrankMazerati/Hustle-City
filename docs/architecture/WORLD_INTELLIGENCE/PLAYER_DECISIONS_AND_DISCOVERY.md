# Player Decisions and Discovery Framework

## Purpose

Different players can reach different people and discover different pieces of the same authored world. Choices shape access, relationships and routes; they do not create separate canonical realities or automatically reveal hidden truth.

## Decision record

Every consequential choice records:
- Stable choice ID and parent scene/mission.
- Player and character IDs.
- Available options actually shown to the player.
- Selected option and timestamp.
- Preconditions and context snapshot.
- Immediate state changes.
- Deferred consequences and follow-up hooks.
- Affected NPCs, relationships, businesses, locations, events and story threads.
- Whether the player understood the consequences at the time.
- Reversibility or compensation rules, if any.

Never record an option as selected if it was not offered. Never infer player intent from a UI hover or an uncommitted selection.

## Consequence channels

A choice may change:
1. **Relationship:** trust, respect, familiarity, fear, debt, loyalty, conflict or disclosure willingness.
2. **Access:** introductions, venue areas, private meetings, schedules, contacts or invitations.
3. **Knowledge route:** which NPC becomes willing to share a clue, which source is encountered, or whether a lead is missed.
4. **World/business state:** operational conditions, resources, financial outcomes and local reputation.
5. **Ambient eligibility:** which conversations, calls, events or approaches can occur.
6. **Long-term story state:** flags and unresolved hooks, without exposing hidden author truth automatically.

## Discovery lifecycle

1. A clue or conversation becomes eligible from world context.
2. The player encounters it (hears, sees, reads, is told, or investigates).
3. The system records the actual encounter and its source.
4. The Afterplay Library adds or updates the player's discovery record.
5. Related claims are linked as support, contradiction or follow-up.
6. The player may investigate, ask a contact, compare accounts, share where permitted, or leave the clue unresolved.

A backend clue the player never encountered must not appear in their journal. A dialogue option that was unavailable must not be represented as a missed discovery unless the game explicitly showed the player that opportunity.

## Player-specific paths without bespoke story duplication

Use one canonical event/story graph with conditional edges. Player decisions determine which edges are traversable. Different players can:
- Meet different contacts first.
- Hear different accounts.
- Build trust with different people.
- Access different private spaces.
- Confirm, dispute or miss different clues.
- Reach the same city-level milestone with different personal knowledge and relationships.

The underlying canonical outcome remains authored and consistent. Some local consequences may branch and persist, but global canon is not rewritten by a player's theory.

## Access evaluation

A disclosure or encounter is eligible only when all required conditions pass:
- Correct city/district/location/time/event state.
- NPC is present and available.
- NPC has the relevant knowledge.
- NPC's role/secret policy allows disclosure.
- Player meets relationship, introduction, reputation or prerequisite conditions.
- Player has not blocked the NPC or disabled the channel.
- The content is not already exhausted or superseded.
- No higher-priority canon/continuity rule forbids it.

Use explicit gates rather than one opaque “relationship score.”

## Afterplay Library

Store the player's encountered information with:
- Source and acquisition method.
- Location and time.
- Claim/evidence type.
- Current status and confidence shown.
- Corroborating/contradicting sources.
- Related people, businesses, districts, events and story arcs.
- Player notes or theory, clearly labeled as the player's interpretation.
- Shareability and privacy classification.

The library is a record of the player's experience, not an omniscient quest tracker.
