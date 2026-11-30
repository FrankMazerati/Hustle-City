# SAM Memory Library: Cards, Tradeable Intelligence, Geography & Environment

**Status:** Memory architecture requirement. This document defines how SAM must organize these subjects; it does not invent unapproved game content or finalize unresolved trade economics.

## 1. Card Library

Store each card template and each played card instance separately.

### Card template fields
- `card_template_id` — stable identifier.
- `card_group_id` and `card_number`.
- `scope` — global, state, city, district, neighborhood or event.
- `city_id`, `district_id`, and related mission/story IDs where applicable.
- `purpose` — investigation, contact, follow-up, route/consolidation, evaluation, boss assignment, reward/finalization, or another creator-approved purpose.
- `prerequisites`, `available_choices`, `outcome_branches`, `dialogue_variants`.
- `source_contacts`, `information_item_ids`, `rewards`, `state_changes`.
- `canon_status`, `approval_state`, `provenance`, `revision`.

### Card instance fields
- `card_instance_id`, `card_template_id`, `player_id`, `playthrough_id`.
- Choices selected, outcome reached, timestamps, dialogue shown, clues actually received, rewards and resulting state changes.
- Keep the actual outcome separate from what the player concluded or believes.

A card is a delivery/interaction container. It is not itself proof that every statement shown by the card is true.

## 2. Tradeable Intelligence Library

Every distinct clue or information claim is its own record. A card may reveal zero, one or many information items.

### Intelligence item fields
- `intelligence_id`, originating `card_instance_id` and `card_template_id`.
- Subject IDs: person, organization, location, meeting place, business, event, vehicle, route or other entity.
- Geographic scope: world, region/state, city, district or specific location.
- Exact claim/clue, source ID/type, discovery timestamp and source lineage.
- Original quality: Correct / Medium / Wrong where that scoring system applies.
- Verification state: unverified, corroborated, verified, contradicted, incomplete, misleading or disputed (use only states approved by the project schema).
- Supporting evidence, conflicting evidence, confidence and last verification event.
- Trade eligibility and explicit allowed conditions.
- Current holder/possession, trade history, previous holders and source-preserving lineage.
- Canonical truth reference (if known), actual player discovery, and player belief as separate linked records.

### Trade rules and safeguards
1. Tradeability is explicit data. SAM must not decide that a clue is tradeable merely because it appears on a card.
2. A trade transfers possession/access to information; it does not change the truth of the information.
3. Preserve the original source, original quality and full trade lineage after every exchange.
4. Trading does not verify a clue. Verification requires evidence from an approved verification process/source.
5. Wrong-for-Wrong is not a valid intelligence exchange under the creator's current direction.
6. Do not invent other exchange values, conversion rates, trade limits or eligibility rules. Keep unresolved economics marked **proposal / awaiting creator decision**.
7. Keep player knowledge separate from player belief. Two players can possess the same clue and interpret it differently.
8. Keep canonical truth separate from all player-facing reports, rumors and theories.

### Relationship to the current Hustle City card sequence
The existing six-card district structure is a project reference, not a blanket assumption for every card group:
- Card 1: initial investigation and two selected choices from the available options.
- Card 2: street-level contact and first intelligence source.
- Card 3: consolidation/follow-up shaped by the earlier choices and discoveries.
- Card 4: mentor evaluation and Information District detective/police contact; second source.
- Card 5: district boss assignment based on prior results.
- Card 6: final evaluation, district outcome, rewards, relationships and access.

SAM must preserve creator-approved changes to this sequence and must not force every future city/story card into this pattern without approval.

## 3. World Geography & Environment Library

These are first-class world entities, not merely decorative asset tags.

### Natural geography and land
- Landforms, terrain, elevation, slopes, valleys, cliffs, soil and ground surfaces.
- Rivers, streams, creeks, lakes, ponds, reservoirs, wetlands, marshes and drainage.
- Oceans, seas, bays, coastlines, beaches, islands, canals and inlets.
- Trees, forests, vegetation, grass, shrubs, parks, gardens and ecological zones.

### Water systems and access
- Water body boundaries, shorelines, depth/current where relevant, entry/exit points, crossings and navigable/non-navigable status.
- Docks, piers, marinas, harbors, ports, boat ramps and waterfront facilities.
- Flooding, water level changes, seasonal conditions and weather-driven effects where the game simulates them.

### Civil and transportation infrastructure
- Roads, streets, avenues, highways, expressways and interchanges.
- Bridges, overpasses, tunnels, underpasses, railways, tracks, stations and transit corridors.
- Airports, terminals, docks, ports, pedestrian routes and service access.

### Watercraft and marine assets
- Boats, yachts, ferries, water taxis, cargo ships and other approved vessels.
- Identity/class, dimensions, appearance, performance, ownership, access, route, mooring/storage, damage/maintenance and related locations.

### Required cross-links
A geography/environment record should link to relevant:
- City, district, neighborhood and map coordinates/geometry.
- Roads, bridges, tunnels, railways and transit routes.
- Buildings, waterfront venues, marinas, ports and properties.
- Characters, businesses, vehicles/watercraft, missions and story events.
- Asset files, source/license, import state and implementation/test state.

SAM should be able to answer practical world questions such as:
- Which neighborhoods are separated by a river?
- Which bridges, tunnels or rail crossings connect them?
- Which roads reach a marina or waterfront venue?
- Can a player walk, drive, ride rail or travel by boat between two locations?
- Which trees, vegetation and terrain assets belong to a particular environment zone?

Do not invent geometry, connectivity, water depth, travel time or access restrictions. Mark unknown values as unknown until sourced or authored.

## 4. Shared record contract

Every record should use stable IDs and, where relevant, include:
- `record_id`, `record_type`, `scope`, `parent_ids`, `related_ids`.
- `canon_status`: approved canon, proposal, hypothesis, deprecated or rejected.
- `provenance`: creator decision, source document, asset source, observed test, NPC report, player discovery or agent proposal.
- `created_at`, `updated_at`, `revision`, `author`, `approval_state`.
- `confidence` and `verification_state` where factual uncertainty applies.
- `change_summary`, `source_links`, `asset_links`, `test_links`.
- `supersedes` / `superseded_by` when records change.

The repository's approved memory files remain the authored source of truth. Runtime indexes and SQLite state may accelerate retrieval, but must not silently override approved records.
