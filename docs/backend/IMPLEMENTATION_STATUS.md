# Hustle City Backend Implementation Status

Updated: 2026-12-02

## Live Supabase project

- Project: Hustle City Shuffle Club
- Ref: `jtkbtogtxfbtammdlewv`
- Region: `us-west-2`
- Database: PostgreSQL 17.12
- Edge Function: `game-api`, active, version 4, JWT verification enabled.
- Scheduled job: `hustle-city-npc-memory-ingestion`, every minute.

## Verified deployment

- 69 public application tables.
- RLS enabled on 69/69 tables.
- No anon/authenticated INSERT or DELETE table grants.
- Direct client writes are restricted to self-profile field updates; gameplay writes are server-authoritative.
- Four wallet currencies are present: Hustle Money, Poker Chips, Wings and Diamonds.
- Twelve approved Hustle City districts and the world/city/district scopes are seeded.
- Private-schema conversation membership helper prevents recursive RLS membership checks.
- Wallet, card, collection, mission, discovery, decision and player-specific story-access database functions are deployed.
- Story-node access conditions support nested all/any/not, mission completion, discovery, decision choice, authored NPC trust thresholds, active world events and city unlocks; unknown rule types fail closed.
- Source-backed NPC memory ingestion queue and scheduled worker are deployed.
- A trusted-workstation bridge now connects the existing single local SAM/Ollama queue to server-side proposal jobs; it returns results only after independent local QA approval. It can enqueue, pull and push approved proposals without exposing the service key to the game client.
- Mission activation validates the six Card 1 options (two right, two middle, two wrong) and requires authored options for Cards 2–6.
- Pack purchase rules cannot be enabled without an available pack and at least one enabled card; collection rules validate configured card counts and asset references.
- Wallet idempotency keys are bound to the player, currency, transaction type and exact amount delta.
- All sixteen Hustle City migrations are recorded in Supabase migration history (including the pre-existing RLS event-trigger migration).
- Supabase security advisor no longer reports public execution of the auth profile trigger. RLS-without-policy INFO findings are expected for intentionally server-only tables. Performance advisor identifies no remaining unindexed foreign keys after adding the runtime-job scope index; unused-index notices are expected on a newly provisioned database with no real traffic.

## Implemented but not end-to-end tested with a real player session

- JWT-authenticated Edge Function request flow.
- Bootstrap and discovery-library queries.
- Wallet spending and idempotency.
- Card-pack open and collection claim flows.
- Mission start and choice flows.
- Public NPC knowledge reads.
- Story access evaluator under the service-role context, including the fail-closed unknown-condition test.
- Cron worker processing a populated memory job.

The cron worker was tested against an empty queue and returned zero processed jobs; two scheduled cron executions were observed succeeding in the run history. No test player, NPC roster, mission content, card pack, or ownership rule was inserted just to simulate production data.

## Not yet complete

1. Real player sign-up/sign-in and authenticated client request testing.
2. Authenticated RLS integration tests with two separate test users.
3. Configure authored NPCs, evidence, knowledge claims, story arcs and mission/card options.
4. Configure pack contents, prices, claim rules, consumption rules and ownership entitlements.
5. Implement additional NPC runtime job handlers for event eligibility, relationship changes and authored story scheduling.
6. Configure the trusted workstation's Supabase URL/service-role environment and local Ollama model, then run and verify the SAM bridge end-to-end. Mocked bridge unit tests are committed; real workstation credentials and live queue round-trip remain untested. No LLM or paid API was added to Supabase.
7. Compile the Unreal plugin in the selected UE5 installation, connect the game's Auth provider, and run packaged-device tests.
8. Full concurrency, economy abuse, social privacy, moderation, recovery and load testing.

## Canon and design boundaries preserved

No new NPC identities, venue ownership, neighborhood ownership, card trading rules, prices, transport schedules, mission content, or story revelations were invented. No player can read NPC canonical truth or private memories. No client-side wallet credit operation exists. Poker Chips remain virtual and non-cash-out.
