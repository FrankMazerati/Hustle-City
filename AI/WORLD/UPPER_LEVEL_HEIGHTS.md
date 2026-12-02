# Upper Level Heights

## Canonical identity

**Upper Level Heights** is an exclusive hillside neighborhood in Hustle City. It is not a separate district. It is planned near the **Get Wild Beach / Marina & Yacht Club side** of the city, on the outskirts of the Downtown area.

The neighborhood has multiple terrain levels, expensive homes, luxury estates, winding roads, elevated overlooks, and dramatic views. It should feel like a desirable coastal-city hillside community rather than a flat subdivision or a single oversized apartment complex.

## Signature estate siting and views

The player's signature estate occupies the highest point of this particular hillside.

Its orientation should create two distinct outlooks:
- **Rear / city-facing side:** a high panoramic view toward Downtown Hustle City and its skyline.
- **Front / waterfront-facing side:** a view toward Get Wild Beach, the Marina & Yacht Club, the yachts, and the waterfront.

Treat these as design goals to validate against the eventual terrain, map orientation, and sightline tests. Do not assume the estate can see both directions from every room or balcony; use the building's orientation, terraces, pool deck, and outdoor living areas to frame each view.

## Named streets

- **Maserati Drive** — signature approach and principal street associated with the hilltop residence.
- **Millionaire's Parkway** — prestigious road running through the luxury-home section.

Additional connecting roads and switchbacks can be named as the neighborhood map is developed. Do not invent final names for those roads until approved.

## Spatial and architectural direction

- Build the neighborhood as a terraced hillside rather than a flat subdivision.
- Use winding roads, switchbacks, retaining walls, landscaped slopes, stair paths, and connecting streets at multiple elevations.
- Roads should cut across the hillside at different heights; some pass below the player's estate while others climb toward the ridge.
- Place several expensive homes across the hillside, with varied setbacks, architecture, pools, balconies, and garages.
- Preserve selected sightlines toward Downtown and toward the beach / marina / yacht waterfront.
- The player's signature estate sits at the highest elevation in this neighborhood, above the other homes.
- The estate concept includes an infinity pool and open balcony, outdoor television, rooftop helicopter landing pad, 30-car garage, live-DJ entertainment space, music studio, candy room, movie theater, basketball court, and additional pool / recreation areas.
- Provide safe, navigable access to rooftops, balconies, pool decks, garages, and the helicopter landing area. Use visible architectural safety barriers and controlled access where appropriate.

## A wider hillside and luxury-home network

Upper Level Heights is one example of a broader city-planning pattern. Hustle City should have **several suitable hillside / elevated luxury residential pockets** around the outskirts of Downtown wherever the terrain, coastline, map scale, and road network support them.

These should be separate, distinct pockets—not copies of Upper Level Heights and not automatically all part of the same named neighborhood. Potential sites should be evaluated around the Downtown perimeter, including suitable elevated coastal or waterfront edges, while respecting existing districts, venues, transport corridors, and neighborhoods.

Each future pocket can have its own identity, architecture, street names, property scale, and view orientation. Some may overlook Downtown, some the beach or marina, and some other recognizable city landmarks. Do not assign final names or exact map locations to these additional pockets until the city map and terrain are reviewed and the user approves them.

## Gameplay opportunities

- Residents and visitors can drive the hillside roads, visit permitted properties, and use designated viewpoints.
- The neighborhood can support luxury property ownership, invitations, private events, parties, live-DJ nights, and social gatherings.
- NPC residents, staff, guests, drivers, and event workers should have schedules and believable arrival/departure behavior.
- The hilltop estate can serve as a high-status player residence and a venue for hosted events.
- Road connections should integrate with Hustle City's destination registry, street wayfinding, traffic, and NPC navigation systems.

## Unreal implementation notes

This is approved world-design canon and an implementation target, not a claim that the neighborhood or estate has already been built in Unreal. Final road geometry, coordinates, property parcels, elevation values, and destination IDs must be authored against the actual world map. Validate terrain height, skyline and waterfront sightlines, road grades, vehicle access, and buildable parcels before locking exact placement. Keep street names and destination data-driven so they can appear consistently on street signs, navigation, maps, and NPC route instructions.


## Initial-player private hillside enclave and map placement

This first luxury hillside enclave is intended as a special early-player residential area, including the user's signature home and a small collection of other expensive houses. It should be tucked just off the ordinary road network, near the Get Wild Beach / Marina & Yacht Club side and on a suitable outer edge of the Downtown area.

### Access sequence

1. A normal city arterial/main road passes the general area.
2. A discreet turnoff leads to a private access road. The entrance should feel like a residential/private-road transition, not a prominent public transit or tourist destination.
3. The road climbs through landscaped slopes and large hillside properties.
4. Branches or short drives connect to several expensive homes at different elevations.
5. The highest road/driveway reaches the player's signature hilltop estate.
6. The road network can connect back down to the main road by another route if terrain permits, creating a loop; otherwise use a properly designed turnaround and emergency/service access.

### Map and navigation treatment

- Treat the enclave as a real explorable part of the world, but not a normal public fast-travel destination in the initial game.
- Do not place it in the main public destination carousel as an obvious travel point. Players discover or receive access through the physical road, invitation, ownership, or progression.
- The private road still belongs in the world road graph so driving, NPC routing, emergency/service access, and navigation can work.
- Public wayfinding should not advertise the estate entrance like a tourist attraction. Use discreet private-road signage, gates, access controls and property numbers.
- Main-road access must remain connected to the city map; the enclave is not an isolated loading-screen pocket.
- Keep the residential parcels and road corridor outside the footprint of established regular travel destinations and avoid blocking Get Wild Beach, the marina, existing beach venues, or Downtown approaches.

### Terrain blockout requirements

- Reserve a broad hillside footprint with enough depth for several terraced parcels, road switchbacks, retaining structures and landscape buffers.
- Grade the hill from the main road to a high ridge. Keep driveways and road grades vehicle-navigable; use switchbacks rather than impossible straight-up slopes.
- The player's estate occupies the highest buildable parcel.
- Orient its outdoor spaces to frame Downtown from the rear/city-facing side and Get Wild Beach / marina / yachts from the front/waterfront-facing side, subject to actual map bearings and line-of-sight checks.
- Put additional large homes on lower shelves and neighboring ridges, preserving sightlines rather than stacking every building directly in front of the others.
- Create a few roadside pull-offs/viewpoints only where safe and physically plausible.
- Reserve room for vegetation, retaining walls, drainage, footpaths, security gates, service access and safe rooftop/pool barriers.

### First-player / founder home treatment

The first playable release should include a small number of exceptional luxury properties in this enclave so early players have aspirational homes and the creator's signature estate is represented. Do not make every parcel identical: vary house footprints, facade style, garage capacity, pool orientation, balcony depth and view corridors. Exact ownership rules, availability, pricing and whether any homes are founder rewards remain progression/economy decisions and are not locked by this map specification.

### Build sequence

1. Use a temporary landscape/terrain blockout to test hill size, road grades, parcel layout and dual view corridors.
2. Place proxy volumes for the main road, private-road entrance, switchbacks, home parcels and the hilltop estate.
3. Check sightlines from the estate's rear and front terraces and from the lower homes.
4. Test driving from the main road to each property, including turning radius, parking, garage entry and emergency access.
5. Only after the layout passes, replace proxies with approved terrain, road, house, foliage, pool and furnishing kits.
6. Stream distant skyline/waterfront dressing separately from the playable enclave; optimize vegetation, house interiors, collision and LODs.

This is a map-planning and content specification, not an actual terrain edit or Unreal level implementation. No coordinates or existing district geometry are changed until the real project map/terrain is available and reviewed.
