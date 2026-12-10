# Hustle City Database Foundation

**Deployment target:** Supabase project `Hustle City Shuffle Club`  
**Project ref:** `jtkbtogtxfbtammdlewv`  
**Region:** `us-west-2`

## Current live deployment snapshot

Verified: 2026-12-10.

- 106 application tables in `public`.
- Row Level Security enabled on all 106/106 tables.
- 22 migrations recorded in Supabase migration history.
- Twelve Hustle City district records exist and retain stable UUIDs.
- The current district canon is: Entertainment, Downtown, Hustle, Trappa, Transportation, Swagger, Diamond, Medical, After Hours, Industrial, Information, and TWELVE.
- World, city, and district scope records are present.
- The `game-api` Edge Function is active at version 5 with JWT verification enabled.
- The scheduled NPC memory-ingestion worker is active.
- Client-facing access is deliberately narrow. The security advisor reports 58 RLS-enabled tables without policies; these remain server-only rather than being opened broadly.

This snapshot includes the foundation plus subsequent backend and NPC/transit migrations. It must not be read as proof that all game systems are populated or playable.

## Foundation migration files

- `supabase/migrations/20261202053041_hustle_city_foundation.sql`
- `supabase/migrations/20261202053104_hustle_city_foreign_key_indexes.sql`
- `supabase/migrations/20261210235600_align_hustle_city_canonical_districts.sql`

The forward district migration preserves existing district UUIDs while replacing the obsolete Financial and Police names with Information and TWELVE, and reorders Industrial/Information to match the current canon.

## Core game systems represented

Player profiles and characters; cities and unlocks; districts, neighborhoods and blocks; crews and memberships; properties and ownership; businesses; wallet accounts, transactions and ledger entries; inventory and collectible cards; packs and venue placements; venues, presence, tables and seats; conversations, participants, messages and contact exchange; city events and participants; vehicles, ownership and trips.

The four wallet currency codes are Hustle Money, Poker Chips, Wings and Diamonds. Balances are ledger-derived; clients must not write balances directly.

## World Intelligence systems represented

World scopes; NPC profiles; NPC memory records; NPC relationships; evidence sources and provenance; knowledge claims and claim/evidence links; player discoveries; player decisions; world events and scoped event links; story arcs and nodes; NPC encounters; mission instances and card results.

Canonical truth, NPC belief, evidence, and player-specific discovery are stored separately. This prevents an NPC rumor or an individual player's theory from silently becoming world canon.

## Safety and access boundary

RLS is enabled on every public application table. Server-only tables intentionally have no client policies. Player-facing reads and writes must use narrowly scoped policies or trusted server-side functions; never grant broad access simply to silence an advisor notice.

The service-role key belongs only in trusted backend/workstation environments. It must never be included in Unreal configuration, client builds, or public source.

## Seeded world data

Only the approved Hustle City identity and twelve canonical district names are seeded. The current list is: Entertainment, Downtown, Hustle, Trappa, Transportation, Swagger, Diamond, Medical, After Hours, Industrial, Information, and TWELVE.

No NPC roster, neighborhood names, venue catalog, mission content, prices, transport schedules, or unresolved mystery revelations are invented by the foundation migration.

## Remaining implementation work

The database is a foundation, not a complete running game. Mission/story content and NPC records still require authored seed data. The Unreal client adapter needs an Unreal Editor build and authenticated client testing. NPC schedule resolution, route planning, dialogue selection, relationship resolution, and the remaining autonomous runtime handlers require implementation and integration tests.
