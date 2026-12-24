# Hustle City — NPC Population & Life Simulation Framework
**Document ID:** HC-NPC-LIFE-001  
**Status:** Foundation implemented in Supabase; behavior rules are the canonical design baseline.  
**Authority:** Creator is Visual Director / Game Architect and retains final approval.

## Purpose
Every persistent NPC has a coherent life: household context, daily and weekly commitments, work or education, travel preferences, routes, current activity, exceptions, and simulation state. NPCs must not appear at arbitrary locations without a schedule, route, valid activity, or explicit exception.

This framework extends the existing `npc_profiles`, `npc_memory_records`, `npc_relationships`, city geography, businesses, properties, venues, vehicles, and world runtime systems. It does not replace identity or memory.

## Core invariants
1. One NPC identity is represented by one `npc_profiles` row and is reused across all simulation tiers.
2. An NPC may belong to at most one active household membership record at a time. Household membership is not property ownership.
3. A schedule is a plan, not proof of physical presence. `npc_activity_states` is the current authoritative activity/location state.
4. Every scheduled off-home activity must have a destination key. A route is generated from the NPC's current location to that destination.
5. Arrival is confirmed before changing the activity state to the destination activity.
6. Employees can also be residents, parents, students, customers, and commuters. Never count their multiple roles as multiple people.
7. Primary transport preference is not a hard lock. Fallback modes may be used when a vehicle, service, route, or stop is unavailable.
8. School and youth routines must be age-appropriate. Younger children require guardian, school transport, or supervised-care arrangements where applicable.
9. Work and school schedules support different days, shifts, holidays, breaks, overnight work, part-time work, seasonal work, and days off.
10. Schedule exceptions override routine entries only for their active time window and must have a recovery outcome.
11. Location validation detects impossible or stale states and sends the NPC to a recovery workflow instead of silently teleporting them.
12. Simulation detail changes by distance/importance, never by changing the NPC's identity or deleting their routine.

## Profile sections and records
| Record | Responsibility |
|---|---|
| `npc_profiles` | Permanent identity, canonical facts, public profile |
| `npc_households` / `npc_household_members` | Home, family/roommate grouping, guardian/dependent links |
| `npc_schedule_templates` | Weekly, school-term, holiday, seasonal, or temporary routine versions |
| `npc_schedule_entries` | Recurring activities, days, times, destinations, priorities |
| `npc_employment_assignments` | Employer, workplace, job, department, shift and work days |
| `npc_education_enrollments` | School/program, grade, school days, hours and after-school plan |
| `npc_mobility_profiles` | Primary/fallback mode, driving eligibility, vehicle and transit access |
| `npc_route_plans` / `npc_route_stops` | Individual trips, transport mode, transfer and stop sequence |
| `npc_activity_states` | Current activity, current location, active schedule/route |
| `npc_schedule_exceptions` | Closures, holidays, illness, emergencies, delays and overrides |
| `npc_simulation_profiles` | Full, scheduled, or background simulation tier |

## Routine generation
- Resolve the NPC's local timezone from their schedule template (Hustle City default: `America/Chicago`).
- Select the active template by effective date and template priority; use the default template if no specialized template applies.
- Expand recurring entries for the current local date using ISO weekday mapping: Sunday=0, Monday=1 through Saturday=6 (PostgreSQL day-of-week numbering).
- Resolve conflicts by explicit priority, then fixed commitments (school/work/appointments), then optional activities.
- Calculate departure time from route estimate plus the entry's travel buffer. Do not schedule arrival after the commitment start.
- Generate a route plan and ordered stops for walking, bicycle, personal vehicle, HCTA bus, HIM Rail, taxi/rideshare, passenger ride, or watercraft.
- Use transit timetable and route data when those systems are available. Until then, transit legs remain planned data and must not invent exact service times.
- Mark an NPC traveling while in transit. Only mark working, at school, shopping, recreation, etc. after arrival validation.
- When a plan cannot be completed, record an exception and choose a valid fallback: alternate mode, later activity, safe waiting location, or return home.
- At end of an activity, transition to the next eligible schedule entry. Days off are real schedule states, not missing data.

## Typical life patterns (illustrative, not locked timetables)
- Young child: home → school/daycare → supervised after-school program or club → family/park activity → home.
- Teenager: home → school → club/sports/music/community activity → home; independent travel depends on age and permissions.
- Adult worker: home → commute → workplace → meal/break → workplace → errands/social/family activity → home.
- Shift worker: schedule may begin/end overnight and may include weekends.
- Senior/retired adult: appointments, shopping, social visits, recreation, volunteering and rest.
- Swag Kids is a youth culture/style/social identity, not a separate age bracket or a reason to stereotype behavior.

## Transportation rules
- Walking: short local trips, pedestrian-safe paths and first/last-mile connections.
- HCTA: inner-city bus routes and stops.
- HIM Rail: inter-district rail corridors and station transfers.
- Personal vehicle: requires a usable vehicle and driving eligibility; include parking/vehicle availability.
- Passenger ride: guardian, family, friend, taxi or rideshare pickup/dropoff.
- Bicycle/watercraft: only where the world route and NPC capability support it.
- Every trip stores origin, destination, mode, status, planned/actual timestamps and route stops.
- NPCs may change modes when disrupted, but the reason is recorded in route/exception metadata.

## Simulation tiers
- **Full:** nearby, important, or actively interacting NPCs; real movement, route execution, and interactions.
- **Scheduled:** city-region NPCs; schedule, trip and activity-state updates without full per-frame movement.
- **Background:** distant NPCs; time-based state progression and aggregated population activity.
All tiers preserve the same profile, schedule, relationships and memory. Tier transitions must not reset routine state.

## Location integrity and recovery
A validator compares current location, activity state, active schedule entry, and route status. Flag:
- active work/school activity without arrival at its assigned destination;
- traveling state without an active route;
- completed route without arrival state reconciliation;
- overlapping high-priority commitments;
- expired or missing schedule templates;
- child/youth travel without required supervision plan;
- route with inaccessible or unknown origin/destination.

Recovery must select a legal destination and mode, record the exception, and update the state only after route completion. Avoid arbitrary teleporting as a normal fix.

## Population census boundaries
Maintain separate counts for unique residents, employees, students, visitors/commuters, passengers, and currently simulated crowds. One person may appear in multiple activity counts but is counted once in unique population. Do not seed thousands of NPCs until building inventory, household capacity, staffing, and schedules are reconciled.

## Security and data governance
All 12 new tables have RLS enabled. No anon/authenticated policies are created; ordinary client access is denied. Trusted server-side services use the service role. Never expose service-role credentials in Unreal, browser, or mobile clients. NPC schedules and household details are server-authoritative.

## Implementation status
- **Completed and verified:** additive schema applied to the Hustle City Supabase project; identity/memory tables retained.
- **Repository package:** schema and framework documentation committed on a feature branch.
- **Not implemented yet:** schedule expansion worker, route planner, transit timetable integration, location validator, recovery worker, and NPC seed population.
- **Next build sequence:** schedule resolver → route planner → activity state machine → exception/recovery handler → simulation-tier scheduler → census/QA tooling.


## Integrity refinements
- A person can move between households over time; only one active/temporarily-away household membership is permitted at once.
- Only one active schedule template may be marked default per NPC.
- Only one active employment assignment may be marked primary per NPC; additional jobs remain supported.
- Foreign-key lookup indexes are included for household locations, school/workplace locations, vehicles, routes and schedule destinations.


# NPC Personality, Social Life, Possessions & City Mobility — v1 Addendum

## Design goal
NPCs are individual people, not interchangeable crowd actors. Their routines establish commitments; personality, needs, preferences, memories, relationships, and city conditions influence moment-to-moment choices. Every choice must remain consistent with age, permissions, resources, current location, and world state.

## Personality and behavior
Each NPC receives an individual personality profile:
- Temperament and trait values: sociability, impulsiveness, conscientiousness, patience and risk tolerance.
- Strengths, weaknesses, quirks, communication style, conflict style and stress response.
- Habits/preferences: coffee and drinks, food, music, fashion, shopping, recreation, travel and social activity.
- Behavioral tendencies are probabilistic weights, not fixed commands. A clumsy character may occasionally spill a drink or bump a display; an absent-minded character may forget an errand sometimes while still having competence, goals and dignity.
- Needs (energy, hunger, thirst, social connection, comfort, hygiene, stress and mood) influence activity selection but never override safety, age limits or essential commitments.

## Memory and continuity
The existing `npc_memory_records` remains the canonical long-term memory store. Social interactions, conversation turns, phone calls, shopping, travel disruptions and significant events emit memory candidates. A server-side memory policy determines personal relevance, how the NPC learned it (witnessed, told, inferred), memory type (fact, opinion, rumor, promise, preference, emotion), confidence, provenance, retention and expiry.
NPCs must not remember events they did not witness, hear about, or reasonably infer. Memories may be incomplete or mistaken, but source and confidence are retained. Repeated ordinary actions are summarized rather than producing unbounded memory rows.

## Friends, coworkers and conversations
- `npc_relationships` remains the directed relationship record for trust, respect, familiarity and relationship type.
- Social groups represent friend circles, coworkers, school clubs, teams, family networks, neighborhood groups and hobbies.
- Social interactions capture event/outcome; chat threads, participants and turns capture who spoke, in what order, and the tone/intent.
- Dialogue uses personality, relationship history, shared memories, mood, setting and knowledge. People can disagree, joke, interrupt, misunderstand, apologize, gossip, make plans and end conversations naturally.
- A conversation is not automatically a permanent memory. Only relevant moments become memory candidates.
- Existing player-oriented `social_conversations` and `messages` remain intact; NPC-to-NPC chat has separate records.

## Phone use
NPCs can call, answer, decline, miss calls, leave voicemail, text and continue a conversation while appropriately stationary or in a safe hands-free context. Do not animate handheld phone use while driving. Calls can be missed because the NPC is busy, asleep, unavailable or has no signal; a missed call may influence later choices and memory.

## Shopping, objects and bags
Inventory tracks what an NPC owns, wears, holds, carries, stores, consumes, loses or leaves in a vehicle. Shopping transactions add purchased items to inventory and can create carried bags. Unreal animation attaches bags to hand, arm, shoulder or cart; capacity and hand occupancy affect whether the NPC can carry more. NPCs browse, compare, try on appropriate items, pay, return goods, leave a store, set bags down, transfer bags to a vehicle or take purchases home. Objects can be lost, forgotten, damaged, gifted or shared; significant changes may create memories.

## Transit and street behavior
Transit tables model the fictional Hustle City network and can later ingest a real-world operator feed through a source adapter. They do not currently connect to a live agency feed and must not present simulated ETAs as real data.

### Bus and rail
Route, stop, trip and stop-time data support schedules and estimated arrivals. NPC journey choice considers walk time to a stop, next departure, transfers, service alerts, crowding, accessibility and personal preference. "Next bus/train" must identify whether its time is scheduled, simulated estimate or operator-feed observation and show last update time. If a bus is missed, delayed, cancelled or a stop closed, NPC may wait, walk to another stop, take another route, call a cab, ask for a ride or revise the destination. HIM Rail and HCTA are distinct services; each route leg retains its own stop sequence.

### Street-running trains and crossings
Crossing events progress: approaching → gates lowering → blocked/train passing → clearing → open. Nearby cars stop before the crossing line; pedestrians use designated safe crossing behavior; vehicles never drive through closed gates. NPCs may wait or choose a legal alternate street. Waiting affects travel time and may cause a missed connection. The crossing reopens only after the train clears and event state becomes open.

### Taxi and rideshare
NPC can request a cab/rideshare with pickup and destination, wait for matching, receive an ETA, board, travel, pay and arrive. Fallbacks include walking/transit or a friend/family ride if no driver is available. Validate driver/vehicle capacity, pickup access, road closures, affordability and passenger safety.

### Traffic and street events
Road incidents represent construction, congestion, collision, flooding, weather hazards, parades, street events and police activity. Time window and affected routes influence travel estimates and detours. A disruption affects only its geographic/time scope.

## City time and real-world information boundaries
Hustle City uses its own authoritative simulation clock and fictional transit schedule. External transit feed integration is a future adapter. Feed source, observed timestamp, freshness and confidence must be retained. If the live feed is unavailable or stale, fall back to last known schedule/simulation state and label it honestly. Never imply real-time operator data until an actual source is connected and validated.

## Example: morning disruption
A young adult who likes coffee leaves home at 7:40, walks to an HCTA stop and checks the next bus. Scheduled departure is 7:52, but an active simulated service alert estimates an 8-minute delay. They walk two blocks to a HIM Rail station instead. At a street-running rail crossing, the train approaches and gates lower; traffic stops. The NPC waits, misses a preferred connection, calls a coworker to say they'll be late, and arrives after shift start. The late arrival is recorded as a schedule exception. The coworker remembers the call; the NPC remembers the delay and may choose another route tomorrow. No teleporting; no claim that the ETA came from a real operator feed.

## Example: personality, shopping and social memory
A friendly but absent-minded NPC meets a coworker after work, chats about a weekend plan, buys coffee and a jacket, and leaves with two shopping bags. They carry one bag in each hand and cannot simultaneously use a handheld phone. They put the bags in their car before calling a friend hands-free. The conversation can create a plan memory for both people, but each retains only what they heard and understood.

## Simulation and performance
Nearby/interacting NPCs use detailed animation and interaction; distant NPCs use scheduled/background transitions. Do not generate full dialogue for every ambient NPC every frame. Use deterministic decision rules, short context windows, event-driven interactions and memory summarization. Preserve continuity across simulation tiers. Every visible action reconciles with authoritative activity state, route, inventory and interaction records.


## Transit query helpers
The database now exposes `get_next_transit_departures(stop_id, after, limit)`, which returns upcoming departures with scheduled, estimated and effective arrival/departure times plus a source label (scheduled, estimated or operator-observed). It also exposes active service-alert and active rail-crossing-state views. These are server-role-only.


# NPC Conversation, Communication & Emotion Engine — v1

## Requirement
Every persistent NPC participates in a shared communication system. Communication is not limited to player-triggered dialogue. NPCs greet, chat, ask questions, joke, disagree, comfort, flirt only where age-appropriate and permitted, make plans, apologize, refuse, misunderstand, end conversations, and communicate by phone or text. The same identity and personality must remain recognizable across every interaction.

## Existing database records are the foundation
- `npc_personality_profiles.communication_style`, temperament, traits, quirks and conflict style shape how the NPC speaks.
- `npc_need_states` supplies current mood/stress/energy and related state.
- `npc_relationships` supplies trust, respect, familiarity and relationship type.
- `npc_memory_records` supplies only the memories the NPC legitimately learned.
- `npc_social_interactions` records the social event and outcome.
- `npc_chat_threads`, `npc_chat_participants`, and `npc_chat_turns` store the conversation, participants, turn order, intent, emotion and context snapshot.
- `npc_phone_sessions` links calls to the same conversation thread when appropriate.
- Existing player-facing conversation/message records remain intact; NPC-to-NPC communication uses the NPC chat records.

## Conversation lifecycle
1. **Notice:** determine whether the NPC notices the other person, recognizes them, is available, and has a reason to engage.
2. **Approach:** choose a socially appropriate distance, body orientation, attention and opening.
3. **Opening:** greeting, introduction, follow-up, question, request, apology, or context-specific opener.
4. **Exchange:** take turns; interpret what was actually said; respond using personality, relationship, mood, knowledge and social context.
5. **Emotional shifts:** emotion can change during the exchange based on what is said and how it is received. A mood is not a permanent emotion.
6. **Resolution:** conversation can end naturally, be interrupted, become tense, reach agreement, create a plan, or remain unresolved.
7. **After-effect:** update social interaction outcome and create memory candidates for relevant moments only. Each participant's memory is independently bounded by what they heard, saw and understood.

## Speech-act and conversation families
The engine must support at least:
- Greetings: hello, good morning, recognition, introductions, returning after absence, greeting a group.
- Everyday talk: weather, commute, food, coffee, work, school, sports, music, fashion, neighborhood happenings and plans.
- Questions and answers: information requests, clarification, curiosity, checking in and follow-up questions.
- Humor: jokes, teasing among people with suitable familiarity, playful banter, sarcasm when appropriate, laughter and failed jokes.
- Serious talk: work problems, family concerns, money stress, safety, conflict, grief, secrets and important decisions.
- Support: encouragement, reassurance, sympathy, listening, advice when requested and offers of practical help.
- Conflict: disagreement, irritation, boundaries, confrontation, refusal, apology, forgiveness and reconciliation.
- Social coordination: invitations, accepting/declining, making plans, changing plans, promises and reminders.
- Closings: goodbye, see you later, take care, good luck, conversation interrupted, polite exit, abrupt exit and follow-up commitment.
- Phone/text: calls, missed calls, voicemail, brief texts and longer exchanges; same voice and relationship context as face-to-face conversation.

## Emotion model
Use a multi-dimensional, time-varying emotional state rather than a single permanent label. Support, at minimum:
- Positive: happy, joyful, excited, amused, playful, affectionate, proud, grateful, hopeful, relieved, curious, calm and content.
- Neutral/mixed: neutral, thoughtful, uncertain, distracted, embarrassed, nostalgic, conflicted and awkward.
- Negative: sad, disappointed, lonely, worried, anxious, frustrated, irritated, angry, jealous, fearful, overwhelmed, ashamed and grieving.
Emotion is expressed through wording, pace, volume, facial expression, gaze, posture, gesture and willingness to continue. Intensity and expression depend on personality, culture/context, relationship, privacy and situation. Do not make every NPC visibly dramatic. A person can hide, suppress, mask or misread an emotion.

## Voice and attitude consistency
Each NPC's communication style defines vocabulary range, sentence length, directness, warmth, humor frequency, formality, slang preference, listening behavior, interruption tendency and expressiveness. These are authored per character and adjusted by relationship and context; no district, race, age group or occupation should be assigned a single stereotyped voice. Characters can code-switch appropriately between friends, work, family and formal settings without losing identity.

## Response decision inputs
Before each turn, evaluate: current intent; conversation topic; speaker and listener identity; relationship; shared and private memories; what each person knows; mood/emotion/intensity; personality and communication style; current activity and time pressure; privacy/noise/crowd; social norms; age and consent/safety constraints; recent turns; and whether the NPC is willing/able to continue.
The responder must not invent shared history, claim knowledge of unseen events, reveal another NPC's private memory, or treat rumor/inference as verified fact.

## Engine layers and implementation strategy
- **Layer A — deterministic social rules:** greeting eligibility, turn-taking, distance, interruption, availability, safety and conversation endings.
- **Layer B — authored dialogue patterns:** reusable intent/response families with variable slots, tone and emotion variants. This provides a reliable free-first baseline.
- **Layer C — optional language generation:** may produce varied natural wording from a constrained context packet. It is optional, budget-controlled and never the authority for world facts, memory writes, relationships or actions.
- **Layer D — animation/performance:** Unreal drives face, gaze, gestures, posture, lip sync, voice and locomotion from the structured intent/emotion output. Animation never decides canonical facts.
- **Layer E — memory and relationship effects:** validated outcomes are written through existing social and memory pipelines, with provenance.

## Performance and continuity
Do not generate dialogue for every NPC continuously. Conversation begins from proximity, recognition, a social event, a call/message, or an explicit player interaction. Nearby active conversations receive full turn resolution; distant conversations may be summarized into event records while preserving participants, outcome and memory candidates. Conversation state survives simulation-tier changes and reconnects.

## Safety, privacy and boundaries
Respect age-appropriate content, consent, personal boundaries, harassment/refusal outcomes, and sensitive/private information. NPCs may decline to talk, walk away, block calls, or ask someone to stop. Do not expose private player or NPC information merely because a character is nearby. Never use demographic identity as a shortcut for personality or dialogue.

## QA acceptance
A single NPC should sound recognizably like themselves across greeting, small talk, humor, serious talk, disagreement, apology and closing. Two NPCs with different personalities should respond differently to the same event. A conversation should change naturally when trust, familiarity, mood, time pressure or shared knowledge changes. NPCs must be able to initiate and end NPC-to-NPC conversations without player involvement.


# NPC Conversation Orchestrator & Mobility Decision Planner — v1

## Deployed database decision services
Two read-only, server-only functions now provide the first runtime decision layer over existing records. Both are `STABLE SECURITY INVOKER`, use a fixed search path, and grant execution only to `service_role`.

### `get_npc_conversation_context(npc_id, other_npc_id, at, topic_key)`
- Requires two distinct active NPC identities.
- Returns each participant's identity/public profile, personality profile, current needs/mood, and directed relationship to the other participant.
- Returns up to 12 unexpired memories belonging to each NPC separately. The function never copies one NPC's memories into the other's packet.
- Reuses the most recent active chat thread shared by both NPCs and returns its latest eight turns for continuity.
- Returns explicit generation constraints: no shared-knowledge assumption, uncertain memories remain uncertain, personality and emotion are separate, and the context packet itself performs no writes.
- This is the trusted server's input packet for the deterministic conversation orchestrator and optional constrained dialogue renderer. It does not generate words, open a thread, append a turn, alter a relationship, or write memories.

### `plan_npc_mobility_options(npc_id, destination_location_key, depart_at, max_wait_minutes)`
- Requires a known current location in `npc_activity_states`; it refuses to plan from an unknown origin.
- Returns walking as a candidate requiring a validated pedestrian path; personal driving is eligible only with license, permission and an assigned vehicle.
- Searches direct same-route/same-direction HCTA/HIM Rail timetable matches between exact origin and destination stop locations. Departure source is explicitly `scheduled`, `estimated`, or `operator_observed`; active service alerts are attached.
- Lists taxi/rideshare and friend/family rides as request candidates only. It does not invent driver availability, consent, fare or ETA.
- Includes active crossing constraints and road incidents touching the origin/destination or matched transit route.
- Never changes location or creates a trip. A downstream route executor must validate geometry, transfers, accessibility, road closures, crossing state, driver/vehicle availability, child supervision, affordability and arrival before changing activity state.

## Runtime boundary / remaining implementation
The conversation renderer/orchestrator still needs to select intent, opener, turn-taking, emotional expression, safe exit and memory candidates, then persist accepted turns and interaction outcomes. The mobility planner still needs graph-based walking/road routes, first/last-mile and transfer search, vehicle/parking checks, taxi dispatch, ride consent, crossing-aware route execution, trip persistence and arrival validation. Neither function claims those downstream services are complete.

No production NPC or transit records were seeded by this change. An empty database is reported honestly; a planner cannot produce real departures until HCTA/HIM Rail agencies, routes, stops, trips and stop times are populated.


## Wardrobes, personal belongings and household life
See AI/KNOWLEDGE/NPC_WARDROBE_HOUSEHOLD_LIFE_FRAMEWORK.md for clothing catalog/asset sourcing, outfit changes, laundry, closet storage, household appliances and stock, food/refrigerator, hygiene, replenishment and household coordination. Reuse existing inventory, shopping, household, needs and schedule foundations. The current NPC inventory is NPC-owned; shared household stock/appliances need a deliberate owner model. A roughly one-month wardrobe rotation is a flexible target adjusted for income, life stage, work, style, storage and laundry access. No wardrobe or household life runtime is claimed implemented.


## Luxury and street-style presentation
The NPC wardrobe and household framework in `AI/KNOWLEDGE/NPC_WARDROBE_HOUSEHOLD_LIFE_FRAMEWORK.md` includes luxury tailoring, luxury streetwear, jewelry-forward looks, nightlife/glamour, independent hustler styles, everyday/budget wardrobes and housing-insecure survival wardrobes. Style, economic circumstance and personality are independent dimensions. Jewelry is an owned inventory asset with authenticity, condition, storage and provenance; grooming and fragrance reflect personal preference and resources. Adult street-economy roles have individual schedules, boundaries, relationships and goals, not fixed stereotypes. Aspirational background NPCs include luxury shoppers, airport travelers, hotel guests, vacationers and event attendees.


## Youth and young-adult urban communities
Hustle City includes age-distinct hip-hop communities: teens 13–17, young adults 18–21, emerging adults 22–25 and established hip-hop community members 25–35. The original age ranges overlap; these bands clarify life stages while allowing shared cultural affiliation. Age is a hard access/autonomy rule. Youth subcultures include hip-hop kids, skateboard kids, bookbag crews, anime-inspired kids, dancers, beatmakers, gamers, sneaker collectors and creative hybrids. They have distinct schedules, interests, wardrobes, hangouts, friendships and mentorships without being reduced to stereotypes or criminality. Minors have school/guardian/safe-travel context and cannot access adult-only venues or adult content. See wardrobe/household framework and YOUTH-001–010 QA.
