# Hustle City Database Foundation

**Deployment target:** Supabase project `Hustle City Shuffle Club`  
**Project ref:** `jtkbtogtxfbtammdlewv`  
**Region:** `us-west-2`

## Deployment status

The initial database foundation has been applied and verified in the live project.

- 58 application tables in `public`.
- Row Level Security enabled on all 58 tables.
- No `anon` or `authenticated` table privileges granted.
- `service_role` has the required server-side table privileges.
- Twelve canonical Hustle City districts seeded.
- World, city, and district scope records seeded.
- Foreign-key covering indexes added.
- Migration history contains the two foundation migrations.

## Migration files

- `supabase/migrations/20261202053041_hustle_city_foundation.sql`
- `supabase/migrations/20261202053104_hustle_city_foreign_key_indexes.sql`

The migration timestamps match the versions recorded by the connected Supabase project.

## Core game systems represented

Player profiles and characters; cities and unlocks; districts, neighborhoods and blocks; crews and memberships; properties and ownership; businesses; wallet accounts, transactions and ledger entries; inventory and collectible cards; packs and venue placements; venues, presence, tables and seats; conversations, participants, messages and contact exchange; city events and participants; vehicles, ownership and trips.

The four wallet currency codes are Hustle Money, Poker Chips, Wings and Diamonds. Balances are ledger-derived; clients must not write balances directly.

## World Intelligence systems represented

World scopes; NPC profiles; NPC memory records; NPC relationships; evidence sources and provenance; knowledge claims and claim/evidence links; player discoveries; player decisions; world events and scoped event links; story arcs and nodes; NPC encounters; mission instances and card results.

Canonical truth, NPC belief, evidence, and player-specific discovery are stored separately. This prevents an NPC rumor or an individual player's theory from silently becoming world canon.

## Safety and access boundary

RLS is enabled everywhere. The first deployment deliberately grants no table privileges to `anon` or `authenticated` and creates no broad client policies. This is a server-only foundation: use a trusted backend with the Supabase service role, and never put that key in a game client.

Before exposing client-facing reads or writes, define and test table-specific RLS policies and RPC/Edge Function boundaries. In particular, wallet mutation, card pack opening, ownership transfers, trading, chat, moderation, and player discovery writes need server-authoritative operations.

## Seeded world data

Only the approved Hustle City identity and twelve district names are seeded: Entertainment, Downtown, Hustle, Trappa, Transportation, Swagger, Diamond, Medical, After Hours, Financial, Industrial, and Police.

No NPC roster, neighborhood names, venue catalog, mission content, prices, transport schedules, or unresolved mystery revelations were invented or seeded.

## Not yet implemented

This is a database foundation, not the complete running game backend. No Edge Functions, game client integration, realtime subscriptions, NPC simulation workers, automated story agent, wallet RPCs, payment flows, or production RLS policies have been deployed. These are separate implementation tasks requiring their own tests and security review.
