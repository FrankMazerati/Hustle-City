# Rooftop Venues, Elevated Spaces & Player Safety

**Status:** approved gameplay direction / implementation specification. This document records the design; it does not claim that rooftop venues, collision systems, train safety or hospital respawn are implemented.

## 1. Rooftop venue experiences

Hustle City should include accessible, playable rooftops on selected high-rise buildings. Rooftops are destinations with real activities, not merely scenery.

Venue types:
- Rooftop restaurants, lounges and fine dining.
- DJ parties, dance events and live performances.
- Birthday celebrations, weddings, private dinners and VIP events.
- Business networking, investor events, fashion shows and product launches.
- Rooftop gardens, outdoor cinema nights and seasonal community events.
- Pool decks and recreational terraces only where the building layout and safety boundaries support them.

Gameplay:
- Players can attend public events, receive invitations, book tables or reserve private spaces.
- Eligible player-owned businesses can host and promote events.
- NPCs arrive, socialize, eat, dance, work shifts, take breaks and leave according to schedules.
- Include staff roles such as security, host, servers, bartenders, DJs, performers and cleaners.
- Event capacity, opening hours, prices, reservations and NPC schedules are data-driven.

## 2. Rooftop and elevated-space safety

All accessible rooftops, balconies, terraces, parking structures, bridges, platforms and elevated walkways need an intentional safety design.

Default protections:
- Code-compliant-looking guardrails/parapets around accessible edges, with no climbable gaps in normal play.
- Collision barriers and safe navigation boundaries at dangerous edges.
- Clear door, stairwell and elevator access; emergency exits remain unobstructed.
- Keep player/NPC navigation paths away from unprotected edges.
- Prevent accidental launch, clipping, physics glitches or uncontrolled ragdoll from sending a character over a boundary.
- For event areas, use discreet safety barriers, planters, glass screens or architectural setbacks that fit the venue.
- Do not rely on an invisible wall as the only safety measure where a visible railing or barrier makes sense.

Optional challenge content must never turn an ordinary rooftop social venue into an accidental-fall hazard. If a future story mission deliberately includes a dangerous situation, it must be clearly signposted, age-appropriate, carefully tested and separate from normal free-roam movement.

## 3. Rail and transit platform safety

HIM underground rail and HCTA transit environments need the same prevention-first approach:
- Platform-edge warning strips, tactile paving, lighting and clear platform markings.
- Barriers or platform screen doors at selected high-traffic underground stations where the environment supports them.
- Safe waiting zones and NPC crowd-flow paths set back from the platform edge.
- Trains follow fixed track corridors with collision and braking zones.
- Players and NPCs cannot casually walk through trains or be pushed into track space by crowd collisions.
- Boarding/alighting occurs at designated doors and stopping points.
- Emergency exits, staff areas and track access remain controlled.
- Platform signage clearly communicates direction, destination, arrival and service disruption.

## 4. Accidents, injury state and hospital recovery

Use a recoverable accident model for unintended falls, collisions and transit mishaps. The goal is to preserve consequences without making routine exploration punishing.

Suggested state flow:
1. **Protected / normal:** ordinary movement and venue activities.
2. **Accident detected:** determine whether the event is a minor stumble, injury, or severe accident using a validated event/collision classification.
3. **Injured / incapacitated:** stop normal movement and show a clear, non-graphic recovery state. Do not reward dangerous behavior.
4. **Emergency response:** optional ambulance/first-responder scene for selected incidents, with short, skippable presentation.
5. **Hospital recovery:** transition the player to an appropriate hospital recovery location, clinic or safe respawn point.
6. **Return to play:** restore control after a brief recovery sequence and show a concise incident/recovery notice.

Design rules:
- Do not depict graphic injury detail.
- Avoid instructional or challenge-like mechanics around jumping, falling or entering train tracks.
- Accidents should be rare because prevention systems work; hospital recovery is a fallback, not the primary safety control.
- Recovery should be short and not trap the player in a long forced cutscene.
- Use a safe hospital spawn point away from roads, vehicles and other hazards.
- Explain any gameplay consequence clearly before applying it.

## 5. Fair consequences and persistence

Recommended default: accidental incidents cause a brief recovery transition, not permanent character deletion. Avoid taking large amounts of Hustle Money or valuable inventory for an ordinary accident.

Potential light consequences, subject to playtesting:
- Short recovery timer or temporary movement restriction.
- A modest, clearly disclosed medical/service fee only if the economy design later supports it.
- Missed portion of an event or work shift if the player chooses to skip the recovery sequence.
- NPCs may react with concern and offer help, without shaming the player.

Never permanently delete a player character because of a routine physics accident. Any more consequential story outcome must be a deliberate, clearly communicated narrative choice rather than an accidental edge collision.

## 6. Testing and acceptance criteria

The built-in tester must include repeatable cases for:
- Walking, running, dancing and crowd movement near rooftop rails.
- Doorways, stairs, elevators, balconies, glass barriers and decorative planters.
- Jump input, sprint momentum, ragdoll, knockback and physics impulses near boundaries.
- Network latency and multiplayer collision/push edge cases, if multiplayer is enabled.
- Train arrival/departure, platform crowd flow, boarding and alighting.
- Accidental collision with train cars and platform-edge boundaries.
- Hospital spawn selection, save/load recovery, reconnects and repeated incidents.
- NPC route navigation and event crowd density at rooftop venues.

Acceptance requirements:
- No ordinary player/NPC path can accidentally route beyond a protected rooftop or platform boundary.
- No normal crowd collision can push a character into a train path.
- Recovery triggers once per incident and cannot duplicate fees or penalties.
- Player state saves safely before/after recovery.
- Respawn always places the character at a validated safe location.
- The user can regain control promptly.

## 7. Implementation dependencies

This feature depends on building interiors/exteriors, collision and navigation, character state/save persistence, transit vehicle collision, hospital locations, NPC schedules, event systems and the built-in tester. Build the prevention and recovery foundation before populating rooftops with dense crowds or opening train platforms to unrestricted movement.
