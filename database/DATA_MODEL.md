# Hustle City — Core Data Model

## Identity and player shell
- Supabase Auth owns authentication identity.
- profiles stores account-level profile data.
- player_characters stores in-world character identities and appearance.
- player_city_unlocks records city access.
- player_home_cities records the selected home city independently of neighborhood ownership.

## World geography
- cities contain reusable city systems with city-specific identity.
- districts represent major city districts.
- neighborhoods belong to a city and may be associated with a district.
- neighborhood_ownership records limited founder/claimant ownership.
- neighborhood_residencies records who lives in or is associated with a neighborhood. Residency does not confer ownership.
- city_blocks represent the 5×5 planning grid within a neighborhood.

Approved planning concept: 7×7 = 49 large boxes, six central districts and 43 potential outer neighborhood boxes. Each outer box contains 25 city blocks. This is long-term capacity, not a launch requirement. Six central district concepts include Diamond, Entertainment, Marina, Fashion/Swagger (working label), Financial, and Downtown. Exact boundaries and final assignments remain open.

## Crews
- crews represent player groups.
- crew_memberships records membership and status.
- crew_leadership records leadership appointments separately from membership and neighborhood ownership.
Working names include Mazerati Boys, Billion Dollar Boys Club, and Million Dollar Row. Mazerati Boys currently uses a Z; names remain editable content.

## Property and businesses
- properties represent real-estate assets.
- property_ownership records player ownership separately.
- businesses represent operating businesses, optionally located at a property.
- business_ownership records ownership separately from property ownership and crew membership.
A player can own a property in one neighborhood and belong to a crew headquartered elsewhere.

## Economy and inventory
- wallet_accounts supports player-owned or crew-owned currency accounts.
- wallet_transactions is the auditable transaction header.
- wallet_entries is the append-only balance-change ledger.
- Currency codes remain separate: HUSTLE_MONEY, POKER_CHIPS, WINGS, and DIAMONDS. City Keys remain a separate access entitlement.
- inventory_items and player_inventory track non-card items.
- collectible_cards, player_cards, card_packs, and card_pack_placements track collectible cards and packs. Five pack slots per location is the current design rule.
The client must never set balances, grant items, authorize ownership, or settle competitive outcomes.

## Venues and social activity
- venues are named interactive destinations.
- venue_presence records player presence.
- venue_tables and table_seats model activity tables and occupancy.
- social_conversations, conversation_participants, and messages model communication.
- contact_exchange_requests models consent-based contact-card exchange.
Poker/card games are optional; the social world must stand on its own.

## Events and transport
- city_events and event_participants establish persistent event and participation records.
- vehicles, vehicle_ownership, and travel_trips provide a foundation for owned transport and destination-based journeys.
Detailed transit lines, stations, schedules, NPC routines, game rounds, and settlement rules are deferred until their contracts are specified.

## Security baseline
The draft enables RLS on every application table and defines no permissive policies. Access remains unavailable to ordinary client roles until table-specific policies and trusted server operations are designed and tested. Never expose service-role credentials in a game client.

## NPC population and life simulation
- `npc_profiles` remains the permanent identity record; `npc_memory_records` remains the persistent experience/memory record.
- NPC household membership, routine templates and entries, employment, education, mobility preferences, trip plans/stops, current activity state, schedule exceptions and simulation tier are normalized into dedicated tables.
- All NPCs are intended to have routines; a missing/invalid routine is a data-quality issue to repair, not a reason to place an NPC randomly.
- Weekly routines support days off, overnight/rotating shifts, school terms, holidays and temporary exceptions.
- Walking, bicycle, personal vehicle, HCTA bus, HIM Rail, taxi/rideshare, passenger rides and watercraft are supported travel modes. Actual transit timetable integration remains a later implementation task.
- Unique population counts must deduplicate residents who also work, study, commute or visit venues.
- See `AI/KNOWLEDGE/NPC_LIFE_SIMULATION_FRAMEWORK.md` for the behavior contract and `database/schema/002_npc_life_simulation_foundation.sql` for the additive schema.


## NPC social/personality and city mobility layer
- `npc_personality_profiles`, `npc_need_states`, and `npc_lifestyle_preferences` define temperament, behavioral tendencies, needs and habits.
- `npc_social_groups`, `npc_social_group_members`, `npc_social_interactions`, and `npc_chat_*` represent friend groups, coworkers, clubs, conversations and dialogue turns.
- `npc_phone_sessions` records calls; `npc_inventory_items` and `npc_shopping_*` record possessions, bags and purchases.
- Transit network records represent agencies, routes, stops, trips, stop times, service alerts, vehicle positions, rail crossings and road incidents.
- `npc_ride_requests` represents cab/rideshare/friend pickup workflows.
- Simulated transit data is not a live operator feed. External feed ingestion requires a validated source adapter and freshness/provenance checks.
- See `AI/KNOWLEDGE/NPC_LIFE_SIMULATION_FRAMEWORK.md` for behavioral rules and `database/schema/003_npc_social_personality_transit.sql` for the schema.


## Transit query helpers
- `get_next_transit_departures(stop_id, after, limit)` returns a stop's upcoming departures and labels the data source.
- `active_transit_service_alerts` and `active_rail_crossing_states` expose current disruption/crossing state for server-side simulation.
- See `database/schema/004_npc_transit_query_helpers.sql`.


## NPC communication and emotion engine
- The existing `npc_personality_profiles.communication_style` is the authored voice/personality contract; it must remain consistent across spoken dialogue, calls and text.
- `npc_need_states` supplies current affect/mood inputs; emotion is dynamic and must not be treated as a permanent personality trait.
- `npc_relationships` informs familiarity, trust, respect and interaction boundaries.
- `npc_social_interactions` records initiation, context and outcome; `npc_chat_threads`, `npc_chat_participants`, and `npc_chat_turns` store multi-party turn order, intent, emotion and context.
- `npc_phone_sessions` connects phone calls to chat threads; text/call dialogue should preserve the same character voice.
- `npc_memory_records` remains the canonical memory store. Conversation turns create memory candidates, not automatic omniscient memories.
- No new conversation tables are required for v1; implement a server-side conversation orchestrator over these existing records before expanding the schema.
- See the Conversation, Communication & Emotion Engine section in `AI/KNOWLEDGE/NPC_LIFE_SIMULATION_FRAMEWORK.md`.


## NPC conversation context and mobility planning services
- `get_npc_conversation_context(uuid, uuid, timestamptz, text)` builds a server-only, read-only two-NPC context packet from identity, personality, needs, directed relationships, participant-owned unexpired memories and the latest shared active chat thread. It does not generate dialogue or mutate state.
- `plan_npc_mobility_options(uuid, text, timestamptz, integer)` builds server-only candidate travel modes from validated current location, mobility permissions, direct same-route/same-direction transit timetable matches, service alerts, active rail crossings and road incidents. It does not create a trip or move an NPC.
- Both functions are `STABLE SECURITY INVOKER`, fixed-search-path, and executable only by `service_role`; anon/authenticated/public execution is revoked.
- Transfer routing, graph-based walk/drive routes, dispatch, consent, route execution, and arrival validation remain separate runtime responsibilities.


## Personal finance, business accounting and city economy
- The current `wallet_accounts`, `wallet_transactions`, and `wallet_entries` are the existing player/crew ledger foundation. They are not yet a complete NPC/business banking system.
- The planned finance framework extends the shared ledger rather than creating a separate transaction table for every activity.
- Canonical value types: HUSTLE_MONEY, POKER_CHIPS, WINGS and DIAMONDS. City Keys remain separate access entitlements, not ordinary bank money.
- Planned capabilities include NPC/household/business/district/institution accounts; checking and savings account purposes; recurring bills and budgets; business income/expenses; payroll linked to `npc_employment_assignments`; banks and branches; currency exchanges; physical cash custody; financial documents; NPC-capable business ownership and acquisition; district fund accounts and reporting.
- Autonomous NPC business purchases require eligibility, due diligence, offer acceptance, sufficient funds/approved financing, escrow/settlement, ownership history and atomic closing.
- See `AI/KNOWLEDGE/CITY_ECONOMY_FINANCE_FRAMEWORK.md`. This is planned/documented only; no new finance schema or runtime is claimed implemented.


## NPC wardrobe, personal belongings and household life
- inventory_items is the shared item catalog; npc_inventory_items tracks individually owned NPC items and supports worn, carried, in-bag, in-vehicle, stored-at-home, consumed and lost states.
- Existing shopping, household membership, needs and schedules provide reusable foundations.
- npc_inventory_items requires an NPC owner and cannot represent shared household stock/appliances. Implementation must choose a generalized inventory-owner model or one household inventory instance structure; do not create per-category tables.
- Wardrobe, outfit selection/change, laundry, closet/dresser/hamper storage, refrigerator/pantry stock, food spoilage, hygiene supplies, household chores and asset licensing are specified in AI/KNOWLEDGE/NPC_WARDROBE_HOUSEHOLD_LIFE_FRAMEWORK.md.
- Status: planned/documented; no new tables or runtime have been deployed for this system.


## Luxury presentation and street-economy inventory
Luxury clothing, jewelry, watches, footwear, grooming products and luggage remain catalog definitions plus owned inventory instances. Chains, pendants, gold/platinum bracelets, diamond earrings, rings and watches need structured item attributes for material, authenticity, condition, value band, provenance and storage/wear state. Do not add one table per jewelry type. Economic circumstance, personal style and personality remain separate. Adult street-economy roles, housing insecurity, luxury shoppers and airport travelers are specified in the NPC wardrobe/household framework. Status: documented, not yet implemented.


## Youth subculture data considerations
Youth group identity is optional, changeable interest/community affiliation, not a fixed NPC class or criminal flag. Age band and legal access derive from birth date/age and are enforced by schedule/venue rules. School/guardian context, friendship bonds, activity participation, backpack contents and owned age-appropriate clothing reuse existing NPC, inventory, household, schedule and relationship structures where possible. Do not create one table per youth subculture. See NPC_WARDROBE_HOUSEHOLD_LIFE_FRAMEWORK.md. Status: documented, not implemented.
