# Hustle City Backend Implementation Status

Updated: 2026-12-10

## Live Supabase project

- Project: Hustle City Shuffle Club
- Ref: `jtkbtogtxfbtammdlewv`
- Region: `us-west-2`
- Database: PostgreSQL 17.12
- Edge Function: `game-api`, active, version 7, JWT verification enabled.
- Scheduled job: `hustle-city-npc-memory-ingestion`, every minute.

## Verified live deployment

- 106 public application tables; RLS enabled on 106/106.
- 23 migrations recorded in Supabase migration history.
- Twelve canonical Hustle City districts: Entertainment, Downtown, Hustle, Trappa, Transportation, Swagger, Diamond, Medical, After Hours, Industrial, Information, and TWELVE.
- All four wallet currencies are present: Hustle Money, Poker Chips, Wings and Diamonds.
- Wallet, card, collection, mission, discovery, decision and player-specific story-access database functions are deployed.
- Story-node access supports nested all/any/not, mission completion, discovery, decision choice, authored NPC trust thresholds, active world events and city unlocks. Unknown rule types fail closed.
- The private story-condition helper is executable by `service_role`; `anon` and `authenticated` cannot execute it.
- Source-backed NPC memory ingestion queue and scheduled worker are deployed.
- A trusted-workstation bridge connects the single local SAM/Ollama queue to server-side proposal jobs. Results return only after independent local QA approval; the service key is never sent to the game client.
- Mission activation validates six Card 1 options (two right, two middle, two wrong) and requires authored options for Cards 2–6.
- Pack purchase rules require an available pack and at least one enabled card; collection rules validate configured card counts and asset references.
- Wallet idempotency keys are bound to player, currency, transaction type and exact amount delta.
- The Supabase security advisor currently reports 58 RLS-enabled tables without policies. These are intentionally server-only tables; do not add broad client policies to silence informational findings.
- The performance advisor reports no unindexed foreign-key finding. Unused-index notices are expected before real game traffic.

## Edge Function mission-read security correction

The deployed version 6 mission read endpoint now:
- Selects only `mission_key`, `title`, `city_id`, and `district_id` from the mission definition.
- Returns player-facing `option_key` and `option_payload` only.
- Does not return `definition_payload`, `result_band`, `points`, or a scoring map.
- Discovery reads omit canonical `claim_status` and evidence internals.
- Public NPC memory reads omit internal `source_evidence_id` values.
- Leaves result bands and scoring resolution in the server-side mission-choice RPC.

The Edge Function was bundled and deployed successfully on 2026-12-10 with JWT verification left enabled. The backend contract workflow also includes a Deno parse/type-check step so malformed TypeScript is caught before a later deployment.

## Implemented but not end-to-end tested with a real player session

- JWT-authenticated Edge Function request flow.
- Bootstrap and discovery-library queries.
- Wallet spending and idempotency.
- Card-pack open and collection claim flows.
- Mission start and choice flows.
- Public NPC knowledge reads.
- Story access evaluator under the service-role context, including fail-closed unknown-condition behavior.
- Cron worker processing a populated memory job.

The cron worker has been observed running successfully; the earlier empty-queue batch test returned zero processed jobs. No test player, NPC roster, mission content, card pack, or ownership rule was inserted just to simulate production data.

## Not yet complete

1. Real player sign-up/sign-in and authenticated client request testing.
2. Authenticated RLS integration tests with two separate test users.
3. Configure authored NPCs, evidence, knowledge claims, story arcs and mission/card options.
4. Configure pack contents, prices, claim rules, consumption rules and ownership entitlements.
5. Implement additional NPC runtime job handlers for event eligibility, relationship changes and authored story scheduling.
6. Configure the trusted workstation's Supabase URL/service-role environment and local Ollama model, then run and verify the SAM bridge end-to-end. Mocked bridge unit tests exist; real workstation credentials and live queue round-trip remain untested.
7. Compile the Unreal plugin in the selected UE5 installation, connect the game's Auth provider, and run packaged-device tests.
8. Full concurrency, economy abuse, social privacy, moderation, recovery and load testing.

## Canon and design boundaries preserved

No new NPC identities, venue ownership, neighborhood ownership, card trading rules, prices, transport schedules, mission content, or story revelations were invented. No player can read NPC canonical truth or private memories. No client-side wallet credit operation exists. Poker Chips remain virtual and non-cash-out.
