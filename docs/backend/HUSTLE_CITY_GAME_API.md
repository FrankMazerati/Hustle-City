# Hustle City Game API

**Live project:** Hustle City Shuffle Club (`jtkbtogtxfbtammdlewv`, `us-west-2`)  
**Function:** `game-api`  
**URL root:** `https://jtkbtogtxfbtammdlewv.supabase.co/functions/v1/game-api`  
**Current deployed version:** 7  
**Authentication:** Supabase user access token; JWT verification enabled.

## Client authentication

Every request supplies:
- `Authorization: Bearer <player_access_token>`
- `apikey: <Supabase publishable key>`
- `Content-Type: application/json` for POST requests.

The function validates the token with Supabase Auth and derives the player ID from the verified user. The client never supplies a player ID. The Supabase service-role key is only read from the Edge Function environment and must never be shipped to Unreal or any other client.

## Read endpoints

| Method and route | Purpose |
|---|---|
| GET `/health` | Authenticated service health and contract version. |
| GET `/bootstrap` | Player profile, characters, four wallet balances, Hustle City and its districts/active venues. |
| GET `/discoveries/library` | The signed-in player's discoveries with safe claim summaries. Canonical-truth flags and evidence internals are omitted. |
| GET `/missions/{mission_key}` | Available mission prompt and option payloads. Correctness bands and points are not sent to the client. |
| GET `/story/available` | Evaluates authored story-node access conditions for the signed-in player and returns only available nodes. |
| GET `/npcs/{npc_id}/knowledge` | NPC public profile and explicitly public memories. Private/shareable memories are not returned. |

## Mutation endpoints

| Method and route | Request fields | Server behavior |
|---|---|---|
| POST `/wallet/spend` | `currency_code`, positive `amount`, `idempotency_key`, optional `source_reference` | Converts amount to a negative ledger delta. No client credit/grant endpoint exists. |
| POST `/cards/open` | `pack_id`, `idempotency_key` | Opens an enabled/configured pack, charges its configured price if applicable, and grants its configured weighted card. |
| POST `/collections/claim` | `rule_id`, `idempotency_key` | Checks the configured collection requirement and configured retain/consume/lock policy, then applies the configured unlock/ownership grant. |
| POST `/missions/start` | `mission_key`, `idempotency_key` | Creates an owned mission instance when an authored definition is available. |
| POST `/missions/choose` | `mission_instance_id`, `card_number`, `choice_sequence`, `option_key`, `idempotency_key` | Validates the authored option, scores right=100/middle=50/wrong=0, enforces two distinct choices on Card 1 and one choice on Cards 2–6. |
| POST `/discoveries/record` | `claim_id`, optional `context`, optional `confidence` | Records an idempotent player-specific discovery. |
| POST `/decisions/record` | `decision_key`, `choice_key`, `idempotency_key`, optional `scope_id` and `context` | Records the player's choice. Consequences are not invented or applied without an authored consequence definition. |

## Database authority and security

- Wallet balances are derived from immutable wallet entries; clients cannot edit balances or post positive credits.
- Wallet mutation, card pack opening, collection claims, mission progression, discoveries and decisions execute through service-role-only database functions behind the authenticated Edge Function.
- The player ID always comes from the validated access token.
- Client table grants are limited to authenticated reads of own rows and approved public catalogs, plus self-profile updates.
- Conversation reads use a private-schema membership helper to avoid recursive RLS policies.
- Canonical NPC truth, knowledge claims, evidence internals, private memory, story-node payloads and runtime jobs are not exposed as client-readable tables.
- All application tables have RLS enabled.

## Card and ownership configuration

The database deliberately contains no invented pack prices, pack inventory, card pools, claim rules, card consumption policy, property ownership share, or vehicle/business eligibility. Configure these records through the trusted backend after the creative/economy rules are approved. Until then, the relevant endpoint returns a configuration/ineligibility error rather than granting free items or assuming ownership.

## Mission authoring

Mission content is stored separately from scoring truth. The read endpoint returns `option_key` and `option_payload`, never `result_band` or `points`. The server resolves the selected option against the private scoring columns. Mission definitions and card options are not seeded yet, so mission endpoints are operational but will reject unconfigured mission keys. A mission cannot be marked available unless Card 1 has exactly six options (two right, two middle, two wrong) and Cards 2–6 each have at least one enabled option.

## NPC memory worker

The database has an active `pg_cron` job named `hustle-city-npc-memory-ingestion`, scheduled every minute. It processes up to ten queued `memory_ingestion` jobs per run. A job payload contains a `memories` array; every memory requires an NPC ID, stable memory key, memory type, content, and source-evidence ID. The worker retries failures with exponential backoff.

This is a deterministic, source-backed memory ingestion worker. It does not call an LLM, invent NPC knowledge, generate dialogue, autonomously create canon, or reveal the Ghost Freight's intentionally unresolved purpose. Other runtime job types remain queued until their processing rules are implemented.

## Unreal Engine 5 adapter

See `ENGINE/unreal/Plugins/HustleCityBackend/`. The plugin supplies a `UGameInstanceSubsystem` for bootstrap, wallet spending, pack opening, collection claims, missions, discoveries, decisions and NPC public knowledge. It accepts the player's access token from the game's Auth layer and the publishable key from project configuration.

The plugin has not been compiled in Unreal Editor or tested in a packaged game in this environment.


## Player-specific story access

The shared story graph is filtered through player-specific conditions. The database evaluator supports nested `all`, `any`, and `not` rules, plus these leaf conditions:

- `mission_completed` with `mission_key`
- `discovery_exists` with `claim_key`
- `decision_equals` with `decision_key` and `choice_key`
- `npc_trust_at_least` with `npc_key` and authored `minimum`
- `world_event_active` with `event_key`
- `city_unlocked` with `city_slug`

Unknown condition types fail closed. An empty condition object is open to all players, so only use it for intentionally public nodes. A node must also belong to an active story arc and have status `available` or `active`. If the arc's `reveal_boundary` contains `access_conditions`, those are evaluated as an additional gate before the node's own `access_conditions`. Unlocked node access is recorded in `player_story_node_access`.

Example authored rule:
```json
{
  "all": [
    { "type": "mission_completed", "mission_key": "district_case_01" },
    {
      "any": [
        { "type": "discovery_exists", "claim_key": "clue_source_01" },
        { "type": "decision_equals", "decision_key": "contact_route", "choice_key": "trusted_contact" }
      ]
    },
    { "type": "npc_trust_at_least", "npc_key": "npc_contact_01", "minimum": 40 }
  ]
}
```

The minimum trust value is authored per rule, not a global assumed game balance. Keep canonical truth and hidden reveal material out of player-facing `node_payload`; place only content intended for the player who meets that node's access conditions.


## Local SAM bridge
The trusted local SAM/Ollama runtime can claim non-memory proposal jobs through `hustle_claim_agent_runtime_jobs`. The workstation bridge is documented in `docs/backend/LOCAL_SAM_SUPABASE_BRIDGE.md`. It stores the service-role key only in the workstation environment, creates local proposal tasks, and returns a result to Supabase only after local independent QA approval. It does not apply proposals to canonical game state. The scheduled database worker continues to handle source-backed NPC memory ingestion separately.
