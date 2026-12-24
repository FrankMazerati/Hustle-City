# Hollywood Hills Luxury Residential Estate

Status: approved world/property concept; design specification only. No Unreal level, building mesh, garage, pool, helipad, or interactive systems are claimed as implemented.

## Property identity

Create a signature hillside luxury residential complex inspired by the Hollywood Hills: elevated above the downtown skyline, with broad panoramic views, modern glass-and-stone architecture, terraced outdoor living, and a private resort/entertainment program. It should read as a believable high-end residence and landmark, not a generic apartment block.

The player's described residence is the flagship private unit/estate within this complex. Preserve the requested scale and amenities as the target design.

## Required amenities

- Open balcony / expansive terrace with unobstructed downtown views.
- Infinity-edge swimming pool positioned to visually merge with the skyline; safe deck circulation, non-slip surfaces, barriers/setbacks, and controlled access.
- Large outdoor television / weather-rated media screen visible from the pool and lounge.
- Rooftop helicopter landing pad with marked approach/landing area, lighting, access control, and a separate safe pedestrian route. Treat it as a functional arrival/departure feature, subject to world-scale and gameplay feasibility.
- Private enclosed 30-car garage (the user initially mentioned 20, then specified 30; use 30 as the current target). Include vehicle bays, circulation aisles, turning space, lighting, access/security, and a lift/ramp connection to the residence. Do not squeeze 30 vehicles into an unrealistic single room.
- Indoor live-DJ / house-party entertainment space with DJ booth, sound system, dance floor, lighting controls, and crowd-capacity-aware layout.
- Dedicated recording/music studio room with acoustic treatment, control room, booth/recording area, and equipment props.
- Dedicated candy room / candy lounge: colorful display shelving, candy counter, seating, themed lighting, and interactive browsing/serving.
- Private movie theater with tiered seating, large screen, projection/audio equipment, dimmable lighting, and accessible entry/exit.
- Basketball court, preferably a private half-court or compact full-court depending on site footprint; include hoop, markings, lighting, and safe perimeter.
- Pool and primary social terrace oriented toward downtown so the skyline is a central part of the experience.

## Spatial organization

1. **Arrival / access:** gated driveway or secure lobby, visitor drop-off, resident access control, elevator/stair core, and discreet service access.
2. **Garage level:** 30-car capacity with logical circulation, vehicle storage, pedestrian-safe paths, and direct secure access to the residence.
3. **Main living level:** open-plan living/dining/kitchen, floor-to-ceiling glazing, skyline-facing balcony, and indoor/outdoor connection.
4. **Entertainment level:** DJ/party room, candy room, movie theater, studio, guest facilities, storage, and sound isolation between rooms.
5. **Outdoor recreation level:** infinity pool, sun deck, outdoor screen/lounge, and basketball court. Terraces may be split across stepped levels to fit the hillside.
6. **Rooftop / aviation level:** helicopter pad, controlled access, marked landing zone, lighting, and protected circulation separated from the social roof area.

The exact floor arrangement can change to suit the terrain and a coherent architectural massing design. The amenities themselves are the requirement.

## World and gameplay integration

- Landmark placement: elevated hillside district with clear skyline sightlines and a visible approach from downtown.
- Access: road route, secure vehicle entrance, pedestrian/lobby entrance, elevator/stair connections, and helicopter arrival as a distinct travel option.
- Ownership: player residence / high-tier property progression; support guest invitations and event hosting.
- Social simulation: DJs, invited guests, party schedules, staff/security, cleaners, studio sessions, movie nights, candy-room visits, pool gatherings, and basketball activities.
- NPC behavior: guests arrive, socialize, dance, use amenities, take breaks, and leave according to schedules and event rules. Staff have shifts and service roles.
- Audio: DJ sound and party audio should be spatialized and attenuate through doors/walls; studio and theater require dedicated audio zones.
- Security and privacy: owner-controlled guest list, event permissions, garage access, elevator access, and restricted helipad access.
- Safety: guardrails/parapets, glass barriers where appropriate, safe pool edges and wet-surface treatment, court perimeter, protected stairs/elevators, and a secure helipad boundary. Prevent accidental falls and unsafe access to the landing area.
- Performance: build as modular reusable room/amenity kits; use instancing/LODs/HLODs and streaming boundaries. Keep high-detail interior props limited to visible/accessible spaces.

## Built-in tester acceptance checklist

- Validate that the 30-car garage physically accommodates 30 vehicles plus safe driving and pedestrian circulation.
- Test vehicle entry, parking, reversing, turning, garage doors, elevator/ramp transitions, and save/load of parked vehicle states.
- Confirm skyline visibility from the pool, balcony, theater-adjacent lounge, and main living areas.
- Test pool, balcony, court, stairs, elevators, and helipad boundaries against falls, clipping, ragdoll/physics launches, and crowd collisions.
- Test DJ event crowd capacity, navigation, audio attenuation, lighting transitions, and emergency egress.
- Test studio/theater/candy-room access and interactions.
- Test guest-list permissions and secure garage/elevator/helipad access.
- Verify NPC schedules and staffing for parties and ordinary non-event days.

## Scope boundary

This document records the approved target design. It is not evidence that the property has been modeled, imported, wired into gameplay, or tested in Unreal. Those stages require the actual project and verified assets.