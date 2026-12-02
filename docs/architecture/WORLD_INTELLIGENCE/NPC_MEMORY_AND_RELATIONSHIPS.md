# NPC Memory and Relationship Framework

## 1. NPC memory model

Each significant NPC has a stable profile plus a chronological memory stream. The profile stores relatively stable identity and personality; the memory stream stores experiences and learned information.

### Profile categories
- Identity: stable ID, display name, aliases, age range where authored, pronouns if authored, role, occupation and home/city scope.
- Characterization: biography, personality traits, voice, speech patterns, values, goals, fears and motivations.
- Social position: affiliations, workplace, family/friend links, public reputation and access roles.
- Behavior: routine, schedule, preferred venues, habits, boundaries and context-sensitive behavior.
- Knowledge: references to claims the NPC knows, suspects, rejects, misunderstands or hides.
- Secrets: restricted records with disclosure conditions; never copied into generic dialogue context.
- Continuity: first appearance, last meaningful encounter, current arc state and version.

### Memory event types
- Episodic: something the NPC personally experienced.
- Semantic: a fact or claim learned from a source.
- Procedural: how to perform a task or navigate a routine.
- Emotional: how an event affected the NPC.
- Social: promises, favors, debts, conflict, trust changes and meaningful interactions.

Each memory event records when/where it happened, participants, source, perception, interpretation, salience, confidence, retention and related entities. The system may summarize older memories, but must preserve source links and important commitments.

## 2. Memory update lifecycle

1. A validated world/player event occurs.
2. Determine which NPCs were present or plausibly informed.
3. Create one memory event per recipient with that recipient's perspective.
4. Add knowledge claims only for what was perceived or communicated.
5. Update relevant relationship dimensions with an explicit reason.
6. Recompute only affected dialogue/access eligibility.
7. Preserve event history and record any correction as a new event.

Do not broadcast every event to every NPC. Distance, schedule, role, communication channels, secrecy and source reliability determine who can learn it.

## 3. Relationship model

Relationships are directed and pair-specific. A-to-B need not equal B-to-A. Player-to-NPC and NPC-to-player views may differ.

Keep dimensions separate:
- Trust: expectation that the other person is dependable.
- Respect: regard for capability, conduct or status.
- Familiarity: how well they know one another.
- Fear: perceived threat or intimidation.
- Debt/obligation: favors, money, promises and outstanding commitments.
- Loyalty: willingness to support or protect.
- Conflict: unresolved disagreement or hostility.
- Disclosure willingness: willingness to share particular information.

Each dimension uses a documented bounded scale (recommended normalized 0–100) with an event-based reason and history. These are design scales, not currently deployed gameplay values. A single aggregate “relationship score” must not replace the dimensions.

## 4. Relationship change rules

- Every consequential change records trigger event, previous value, new value, actor, time and reason.
- Positive behavior does not erase a serious betrayal automatically.
- A high trust value does not grant access to every secret; information-specific conditions still apply.
- Fear is not trust; obedience caused by fear is not loyalty.
- Familiarity can increase without trust.
- Respect can rise after a difficult decision even if the NPC dislikes the player.
- Debts and promises remain explicit until fulfilled, forgiven, disputed or expired by authored rule.
- NPCs may remember a broken promise even if the player does not see a numerical penalty.
- Player privacy, consent and block settings override NPC approaches and social invitations.

## 5. Example

A rail worker tells the player that a manifest was changed after the final inspection. The worker's memory records a direct conversation with the player and a first-hand observation of the paperwork. A supervisor who hears the worker repeat it gets a second-hand claim, not the worker's first-hand memory. A third NPC who only hears a rumor receives a lower-reliability claim. If the player helped the worker earlier, disclosure willingness may be higher, but the worker still cannot reveal the identity of a person they never saw.

## 6. Performance and retention

Use bounded retrieval: load a small relevant memory summary plus selected event records, not the entire lifetime transcript. Pin critical commitments, safety boundaries, story-critical memories and unresolved relationship events. Summaries must retain IDs and provenance so a later retrieval can inspect the original event.
