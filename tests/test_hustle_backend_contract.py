import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class HustleBackendContractTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_unreal_plugin_descriptor_is_valid(self):
        descriptor = json.loads(self.read("ENGINE/unreal/Plugins/HustleCityBackend/HustleCityBackend.uplugin"))
        self.assertEqual(descriptor["Modules"][0]["Name"], "HustleCityBackend")

    def test_edge_function_dependency_is_pinned(self):
        deno = json.loads(self.read("supabase/functions/game-api/deno.json"))
        self.assertEqual(deno["imports"]["@supabase/supabase-js"], "npm:@supabase/supabase-js@2.120.0")

    def test_edge_function_authenticates_and_uses_server_identity(self):
        source = self.read("supabase/functions/game-api/index.ts")
        self.assertIn("auth.getUser(token)", source)
        self.assertIn("const player=ad.user.id", source)
        self.assertIn("JWT verification enabled", self.read("docs/backend/HUSTLE_CITY_GAME_API.md"))
        self.assertIn("p_amount_delta:-amount", source)
        self.assertNotIn("p_amount_delta:amount", source)

    def test_game_api_routes_are_documented(self):
        source = self.read("supabase/functions/game-api/index.ts")
        for route in (
            "bootstrap", "discoveries/library", "wallet/spend", "cards/open",
            "collections/claim", "missions/start", "missions/choose", "story/available",
            "discoveries/record", "decisions/record",
        ):
            self.assertIn(route, source)

    def test_player_reads_omit_canonical_status_and_evidence_internals(self):
        source = self.read("supabase/functions/game-api/index.ts")
        discovery_route = source.split('if(req.method==="GET"&&path==="discoveries/library"){', 1)[1].split('if(req.method==="GET"&&path.startsWith("missions/")){', 1)[0]
        npc_route = source.split('if(req.method==="GET"&&path.startsWith("npcs/")&&path.endsWith("/knowledge")){', 1)[1].split('if(req.method==="GET"&&path==="story/available"){', 1)[0]
        self.assertNotIn("claim_status", discovery_route)
        self.assertNotIn("source_evidence_id", npc_route)

    def test_mission_read_api_does_not_disclose_scoring_or_correctness(self):
        source = self.read("supabase/functions/game-api/index.ts")
        mission_route = source.split('if(req.method==="GET"&&path.startsWith("missions/")){', 1)[1].split('\n  }', 1)[0]
        self.assertNotIn("result_band", mission_route)
        self.assertNotIn("definition_payload", mission_route)
        self.assertNotIn("scoring:", mission_route)
        self.assertIn('return reply({mission:mission.data,options:options.data??[]});', mission_route)

    def test_all_four_wallet_currencies_are_in_schema(self):
        sql = self.read("supabase/migrations/20261202053522_hustle_player_services_security.sql")
        for currency in ("HUSTLE_MONEY", "POKER_CHIPS", "WINGS", "DIAMONDS"):
            self.assertIn(currency, sql)

    def test_privileged_wallet_function_is_service_role_only(self):
        sql = self.read("supabase/migrations/20261202053522_hustle_player_services_security.sql")
        self.assertRegex(sql, r"revoke all on function public\.hustle_wallet_apply_delta")
        self.assertRegex(sql, r"grant execute on function public\.hustle_wallet_apply_delta[^;]+to service_role")
        self.assertNotRegex(sql, r"grant execute on function public\.hustle_wallet_apply_delta[^;]+to authenticated")
    def test_wallet_idempotency_key_is_bound_to_payload(self):
        sql = self.read("supabase/migrations/20261202054115_hustle_wallet_idempotency_binding.sql")
        self.assertIn("prior_meta->>'currency_code' is distinct from p_currency_code", sql)
        self.assertIn("prior_type is distinct from p_transaction_type", sql)

    def test_story_access_engine_supports_player_specific_conditions(self):
        sql = self.read("supabase/migrations/20261202054304_hustle_player_story_access_engine.sql")
        for condition in ("mission_completed", "discovery_exists", "decision_equals", "npc_trust_at_least", "world_event_active", "city_unlocked"):
            self.assertIn(condition, sql)
        self.assertIn("player_story_node_access", sql)

    def test_story_access_helper_is_executable_only_by_trusted_backend(self):
        sql = self.read("supabase/migrations/20261202054312_hustle_story_access_runtime_permissions.sql")
        self.assertIn("grant usage on schema private to service_role", sql)
        self.assertIn("grant execute on function private.hustle_eval_story_condition(uuid,jsonb) to service_role", sql)
        self.assertIn("revoke all on function private.hustle_eval_story_condition(uuid,jsonb) from public,anon,authenticated", sql)
    def test_story_arc_reveal_boundary_is_an_additional_gate(self):
        sql = self.read("supabase/migrations/20261202054442_hustle_story_arc_reveal_boundaries.sql")
        self.assertIn("n.reveal_boundary->'access_conditions'", sql)

    def test_unreal_client_never_contains_service_role_secret(self):
        source = self.read("ENGINE/unreal/Plugins/HustleCityBackend/Source/HustleCityBackend/Private/HCGameApiSubsystem.cpp")
        header = self.read("ENGINE/unreal/Plugins/HustleCityBackend/Source/HustleCityBackend/Public/HCGameApiSubsystem.h")
        self.assertNotIn("SUPABASE_SERVICE_ROLE_KEY", source)
        self.assertNotIn("SUPABASE_SERVICE_ROLE_KEY", header)
        self.assertNotIn("service_role_key", source.lower())
        self.assertNotIn("service_role_key", header.lower())
        self.assertIn('TEXT("Authorization")', source)
        self.assertIn('TEXT("apikey")', source)

if __name__ == "__main__":
    unittest.main()
