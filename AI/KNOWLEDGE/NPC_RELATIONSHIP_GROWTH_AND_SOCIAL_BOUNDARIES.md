# Hustle City — NPC Relationship Growth, Authored Conversation & Social Boundaries

**Document ID:** HC-NPC-SOCIAL-002  
**Status:** Design and data foundation proposed on `feature/npc-relationships-dialogue-boundaries-v1`; not a runtime implementation.  
**Authority:** Creator is Visual Director / Game Architect and retains final creative approval.

## 1. Design promise

Every persistent NPC is an individual who can recognize the player, remember meaningful interactions, develop a relationship, grow through their own life experiences, and choose whether to engage. The system uses authored dialogue, deterministic rules, recorded state, and animation cues. It does **not** generate NPC dialogue with a generative AI model at runtime.

NPCs must be allowed to like, respect, trust, feel comfortable around, avoid, dislike, or distrust the player independently. A high value in one dimension must not automatically raise every other dimension.

## 2. Relationship dimensions

Store directed player-to-NPC relationship state per pair. Recommended normalized values are 0–100:

- **Familiarity:** recognition, shared encounters, and knowledge of who the other person is.
- **Trust:** confidence that the player is honest, reliable, discreet, and safe to depend on.
- **Respect:** regard earned through conduct, competence, boundaries, and consistency; fear is not respect.
- **Comfort:** how relaxed the NPC feels in the player's presence and in the current interaction.
- **Friendship:** strength of the voluntary social bond, shared history, and mutual interest.
- **Affection:** optional, separate and age-/consent-gated; never inferred automatically from friendship.

Also track short-lived state separately: current mood, stress, irritation, embarrassment, fear, interest, availability, and conversation willingness. Mood can change quickly; relationship history changes more gradually.

Relationship state is directed: NPC A's trust in the player is not necessarily equal to the player's trust in NPC A. NPC-to-NPC relationships use the same model with two NPC identities.

## 3. Relationship stages are labels, not hard gates

Suggested presentation stages: Stranger → Recognized → Acquaintance → Friendly → Friend → Close Friend. Stage calculation may use a weighted combination of familiarity, trust, comfort, and friendship, but individual dialogue and actions must inspect the underlying dimensions. A character can be a respected professional contact without being a friend. A person can know the player well but dislike them.

Do not make relationship stages a simple grind. Repeated greetings alone have diminishing returns. Meaningful actions, shared experiences, keeping or breaking promises, listening, appropriate help, boundaries, and betrayal matter more.

## 4. How relationships change

Each interaction emits a structured event with actor, target, context, action, outcome, witnesses, timestamp, and evidence/provenance. A deterministic relationship resolver applies bounded changes based on:

- NPC personality and conflict style;
- current mood, stress, and availability;
- existing relationship values and prior history;
- whether the action was welcome, useful, truthful, respectful, intrusive, or harmful;
- whether a promise was kept or broken;
- repetition and cooldowns;
- severity and whether the NPC directly witnessed the event.

Examples:
- Remembering an NPC's name or a detail they shared may increase familiarity.
- Keeping a promise can increase trust; breaking it can reduce trust more than an ordinary missed conversation.
- Helping without demanding repayment can improve trust and friendship.
- Respecting a refusal or giving someone space can improve comfort and respect.
- Listening and following up later can deepen friendship.
- Repeated unwanted interruption, insults, public embarrassment, intimidation, or blocking movement can reduce comfort and trust.
- A single positive event does not erase a serious betrayal. Repair requires acknowledgment, changed behavior, and time.
- Do not grant relationship changes for actions the NPC did not see, hear about, or reasonably infer.

Use diminishing returns for repeated low-value actions and configurable caps/cooldowns. Preserve event provenance so relationship changes can be debugged.

## 5. NPC personal growth

NPCs have a stable identity and core personality, but they are not frozen. Track growth in learnable areas such as communication confidence, conflict-management skill, professional competence, independence, social confidence, and resilience. Growth results from the NPC's own schedule, choices, training, relationships, setbacks, goals, and opportunities—not only from player interaction.

Examples:
- A reserved NPC may gradually become more comfortable initiating conversations after positive social experiences.
- An ambitious NPC may develop a business, learn a skill, and ask the player for advice.
- A guarded NPC may learn to trust a small number of reliable people, without becoming universally trusting.
- An NPC may improve their circumstances through work, education, saving, or social support.

Growth changes tendencies and available choices gradually. It must not rewrite core identity, heritage, appearance, or personality into stereotypes. Growth can be positive, neutral, or setbacks; avoid a universal linear “level up.”

## 6. Social circles and reputation

NPCs may belong to friend circles, families, work groups, clubs, neighborhood groups, and other social networks. A player's relationship with one NPC may influence whether others recognize the player, hear a story, or offer an introduction, but it must not automatically make the whole group friendly.

Information passed through a social circle must preserve source and confidence: witnessed, heard directly, relayed by a known person, rumor, or uncertain inference. Each NPC forms their own opinion based on personality, trust in the source, and their own experiences. Avoid omniscient group reputation.

## 7. Authored conversation system and the 100,000-variation target

The design target is **100,000+ distinguishable conversation outcomes/variations**, not 100,000 hand-written full scripts and not 100,000 guaranteed unique voice recordings.

Achieve scale with reusable, human-authored content:
1. Authored dialogue intents and conversation graphs (greeting, introduction, small talk, question, follow-up, joke, help, invitation, apology, disagreement, refusal, exit, etc.).
2. Multiple authored line variants per intent and personality/communication style.
3. Context slots selected from approved game data (NPC/player names, known places, shared activities, remembered plans, current activity, time-of-day greetings, city events).
4. Conditional branches driven by relationship values, mood, memory, topic knowledge, recent history, location, audience, and current world state.
5. Response and animation pairings (look, glance away, smile, pause, shrug, turn, keep walking, step aside, gesture, call for help).
6. Per-NPC/player history, line cooldowns, recent-line exclusion, topic cooldowns, and repetition detection.

A combinatorial content matrix can exceed 100,000 valid combinations while all spoken text remains selected from authored lines and approved slots. Count only combinations that pass validation and produce distinguishable player-facing outcomes. Do not claim 100,000 unique authored sentences if the content is assembled from reusable pieces. Maintain a coverage report for authored line count, branch count, eligible combinations, and tested combinations.

No runtime generative dialogue. If voice input is later added, speech recognition maps player speech to a supported intent or fallback; NPC replies remain authored. Arbitrary speech that cannot be confidently mapped should receive a neutral clarification or no response, not invented understanding. Voice recording/TTS is a separate production decision and must use permitted voices/assets.

## 8. Conversation selection pipeline

1. Gather a bounded context snapshot: speaker, target, relationship, mood, activity, location, time, recent interactions, known memories, audience, and safety state.
2. Determine notice/availability: does the NPC notice the player, recognize them, have time, and want to engage?
3. Resolve intent from Quick Talk, a selected response, or (future optional) speech-to-intent.
4. Filter authored nodes by intent, age/content rules, personality, relationship, knowledge, setting, and branch conditions.
5. Apply cooldown and repetition filters.
6. Select deterministically using seeded weighted selection so a saved/replayed test is reproducible.
7. Play authored text/voice and matching animation/body-language cue.
8. Record the turn and only the memory candidates each participant could reasonably learn.
9. Apply relationship and mood changes from the interaction outcome.

If no valid response exists, use a safe authored fallback: ignore, brief neutral response, clarification, or polite exit. Never fabricate a fact or pretend the NPC remembers something absent from their memory.

## 9. Street-level boundary and obstruction behavior (no hit button)

Hustle City does not provide a player hit/punch button as part of this social interaction design. Ordinary verbal conflict should be handled through dialogue, body language, movement, boundaries, avoidance, and social consequences—not a mandatory fight.

Example scenario:
- Player shouts an aggressive or insulting line such as “What the fuck you doing in this game?”
- NPC personality, stress, familiarity, and current activity determine whether they glance at the player and ignore them, give a short response, or disengage while continuing their route.
- If the player walks directly into the NPC's path, the NPC may slow, stop at a safe distance, look toward the player, and say an authored line such as “Man, what's your problem?”
- The NPC attempts a legal side-step or alternate path when one exists.
- If the player repeatedly blocks the route, the NPC can say “I'm not doing this with you. Move,” increase personal-space distance, abandon the encounter, choose another safe route, ask a nearby person/security for help, or report persistent harassment where appropriate.
- A calm NPC may simply leave. A confident NPC may set a firm verbal boundary. An anxious NPC may seek a populated/safe location. A trusted friend may ask what is wrong. A busy worker may prioritize their task and disengage.

### Obstruction state machine

Suggested states: `unaware` → `noticed_obstruction` → `brief_boundary` → `attempt_reroute` → `disengage` → optional `seek_assistance`.

Rules:
- Use navigation/pathfinding and collision avoidance; do not let the NPC remain trapped in an endless dialogue loop.
- Keep personal-space distance; do not force physical contact or automatically escalate to violence.
- Try a small side-step, wait, or alternate path only if safe and navigable.
- After a configurable number/duration of repeated blocks, end the interaction and prioritize a safe exit or assistance.
- Record obstruction as an event; relationship effects depend on severity, personality, and context. A single accidental crossing should not be treated like deliberate repeated harassment.
- NPCs should not attack the player in response to ordinary insults or path obstruction. If a separate, explicitly designed combat/crime system is ever approved, it must be separately specified and must not be smuggled into this social system.
- Avoid soft-locks: if no valid path exists, use a short bounded wait, a safe alternate waypoint, or a controlled recovery location. Never teleport as the ordinary first response.
- NPC dialogue and movement must respect age-appropriate content and the game's safety rules.

## 10. Example authored exchange

**Context:** An adult NPC is walking to work, has low familiarity with the player, and is in a hurry.

**Player:** “What the fuck you doing in this game?”  
**NPC option A — avoidant:** (brief glance, keeps walking; no reply)  
**NPC option B — assertive:** “I'm going about my day. What's up with you?” (continues walking)  
**NPC option C — irritated:** “Man, what's your problem?” (slows and attempts to move around the player)  
**Player blocks the route again.**  
**NPC:** “I'm not doing this with you. Move.” (tries alternate path; may seek assistance if repeatedly obstructed)

The selection is based on the NPC's authored conflict style, mood, relationship, current activity, and available navigation. The same player line should not force the same response from every NPC.

## 11. Persistence and integration

Reuse existing Hustle City foundations rather than replacing them:
- `npc_relationships` for directed relationship dimensions and type;
- `npc_personality_profiles` for stable personality and conflict style;
- `npc_need_states` for current mood/stress/energy;
- `npc_memory_records` for sourced, bounded memories;
- `npc_social_interactions` for event/outcome records;
- `npc_chat_threads`, participants, and turns for conversation continuity;
- `npc_social_groups` and membership for social circles;
- `npc_profiles` and schedule/activity records for identity and current life context.

Before changing the database, inspect the deployed schema and existing constraints. Add only missing fields/tables through additive migrations. Do not duplicate existing relationship, memory, chat, or social tables. Relationship and conversation state are server-authoritative; never expose service-role credentials to Unreal/mobile clients.

## 12. Performance and simulation tiers

Only nearby or active interactions need full conversation evaluation and animation. Scheduled/background NPCs update relationships from meaningful events and bounded summaries, not per-frame dialogue. Cache authored content by locale/version, keep context snapshots compact, and avoid evaluating every possible branch every frame. Preserve the same relationship and memory across full, scheduled, and background simulation tiers.

## 13. Acceptance tests

- Two NPCs respond differently to the same insult because their traits, mood, relationship, and activity differ.
- A busy NPC can ignore the player and continue walking without a dialogue lock.
- A player blocking a path triggers a bounded boundary/reroute/disengage sequence; the NPC never loops forever.
- A one-time accidental crossing has a milder effect than deliberate repeated obstruction.
- Repeated greetings have diminishing relationship returns.
- Keeping and breaking a promise produce different trust outcomes.
- Friendship, trust, respect, comfort, and familiarity can move independently.
- NPC-to-NPC relationship directionality is preserved.
- NPC social-circle introductions do not automatically create friendship.
- NPC growth changes learned skills/tendencies gradually without erasing identity.
- Dialogue selection uses authored lines only; no generative model is called.
- A content coverage report can demonstrate at least 100,000 eligible distinguishable combinations before the target is marked achieved.
- Memory records retain source/provenance and do not claim events an NPC did not witness or learn.
- Age, consent, content, and safety filters run before selecting dialogue.

## 14. Implementation status and next engineering steps

This branch adds the design contract, versioned configuration, JSON schema, and structural tests. It does not implement Unreal behavior, runtime dialogue selection, animation, pathfinding, or a deployed database migration.

Recommended implementation order:
1. Verify deployed `npc_relationships` columns and existing memory/chat schema.
2. Add missing relationship dimensions only if needed; create an additive migration and RLS policies if new storage is required.
3. Implement authored dialogue catalog validation and deterministic selector.
4. Implement relationship event resolver and bounded growth updates.
5. Implement NPC notice/availability/obstruction state machine with navigation integration.
6. Add automated simulation tests and content coverage tooling.
7. Connect Unreal dialogue, animation, and movement presentation.
