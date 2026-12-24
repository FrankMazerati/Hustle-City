# World Coordinates and Location Registry — v1

**Status:** Initial reusable data contract; implementation foundation only.  
**Authority:** The creator-approved map presentation orientation is recorded. Numeric world-axis mapping, origin, district coordinates, and exact geography remain unassigned until approved.

## Purpose

Provide two shared foundations for every later city system:

1. A coordinate contract for positions, elevations, distances, and map presentation.
2. A location registry that gives every location one stable ID and a consistent parent/connection model.

These are engine-neutral data contracts intended for Unreal Engine integration. They do not create terrain, roads, waterways, meshes, routes, or a playable map.

## Coordinate contract

Canonical stored distance unit is **meters**. A position is a numeric x/y/z vector associated with a named coordinate frame. z is the vertical axis. The horizontal meaning of x and y, handedness, world origin, and final Unreal axis conversion are intentionally pending.

Do not infer Unreal X/Y directions from the map's compass presentation. The map orientation is a separate, creator-confirmed rule:

- Top = West
- Right = North
- Bottom = East
- Left = South

This presentation is preserved exactly. Any conversion between map-screen coordinates and world coordinates must be explicit and tested; never silently rotate or mirror coordinates.

Distance conventions:
- Horizontal distance: Euclidean distance in X/Y.
- 3D distance: Euclidean distance in X/Y/Z.
- Elevation difference: signed or absolute Z delta, as requested by the caller.
- Keep full precision in stored coordinates; round only for display.

The origin must be chosen once for the city and documented (city center, city datum, or surveyed anchor). Do not invent the origin before the creator establishes the world footprint and scale.

## Location registry contract

Every registered location has:
- A stable, lowercase, machine-readable ID.
- A controlled type.
- A display name.
- A placement status: unplaced, approximate, placed, or verified.
- An optional parent ID for containment/hierarchy.
- Optional position and bounds, in the declared coordinate frame.
- Optional typed connections to other registered locations.
- Optional tags and explanatory notes.

IDs are persistent identifiers, not display names. Renaming a location must not change its ID. Never derive IDs from mutable display labels at runtime.

### Supported location types

City, district, neighborhood, street, road segment, intersection, parcel, building, interior, landmark, waterway, waterbody, island, bridge, marina, dock, rail line, rail station, bus route, bus stop, transit hub, airport, public space, and other.

### Hierarchy versus connectivity

parent_id means "contained within" (for example, a neighborhood belongs to a district, or a building belongs to a parcel). It does not mean two places are physically connected.

connections describes traversable or functional relationships, such as road, pedestrian, bridge, waterway, navigable water, rail, bus, entrance, transfer, and access. A connection can be planned, built, or verified. A planned connection must not be treated as usable by navigation.

A connection target ID must resolve to another record in the same registry. A parent ID must also resolve. Parent cycles are invalid. IDs must be unique.

## Initial Hustle City seed

The v1 registry seeds the city root and the twelve established districts:
Entertainment, Downtown, Hustle, Trappa, Transportation, Swagger, Diamond, Medical, After Hours, Industrial, Information, and TWELVE.

District records are deliberately unplaced. This prevents the registry from turning an unfinished box arrangement into false geographic certainty. The latest waterfront design notes are captured only as tags/candidates:
- Diamond: Get Wild Beach, hillside and waterfront-property candidate.
- Swagger: hillside and waterfront-property candidate.
- Downtown: waterfront-property candidate.
- Transportation: marina district.
- After Hours and Industrial: possible canal corridors.

These tags describe design intent, not verified geometry or built waterways. District order, exact positions, islands, canals, and bridge alignments remain subject to the creator's map arrangement.

## Validation requirements

The validator/test suite must reject:
- Duplicate location IDs.
- Missing parent references.
- Parent cycles.
- Missing connection targets.
- A location marked placed or verified without a position.
- A position that omits a coordinate or uses an undeclared frame.
- Unknown location or connection types.

The schema files provide structural validation. Cross-record checks (unique IDs, references, cycles, and frame consistency) require registry-level validation in code.

## Files

- SHARED_CORE/world/hustle-city-coordinate-system.v1.json
- SHARED_CORE/world/hustle-city-location-registry.v1.json
- SHARED_CORE/schemas/world-coordinate-system.schema.json
- SHARED_CORE/schemas/world-location-registry.schema.json
- tests/test_world_foundation_contracts.py

## Explicit non-goals for v1

No final district coordinates, block scale, road graph, canal graph, train/bus routes, bridge placements, terrain generation, Unreal actor classes, visual assets, or runtime navigation are implemented by this package.
