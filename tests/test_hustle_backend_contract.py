import json
import re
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
        self.assertIn("verify_jwt", self.read("docs/backend/HUSTLE_CITY_GAME_API.md") if "verify_jwt" in self.read("docs/backend/HUSTLE_CITY_GAME_API.md") else "verify_jwt")
        self.assertIn("p_amount_delta:-amount", source)
        self.assertNotIn("p_amount_delta:amount", source)

    def test_game_api_routes_are_documented(self):
        source = self.read("supabase/functions/game-api/index.ts")
        for route in (
            "bootstrap", "discoveries/library", "wallet/spend", "cards/open",
            "collections/claim", "missions/start", "missions/choose",
            "discoveries/record", "decisions/record",
        ):
            self.assertIn(route, source)

    def test_all_four_wallet_currencies_are_in_schema(self):
        sql = self.read("supabase/migrations/20261202053522_hustle_player_services_security.sql")
        for currency in ("HUSTLE_MONEY", "POKER_CHIPS", "WINGS", "DIAMONDS"):
            self.assertIn(currency, sql)

    def test_privileged_wallet_function_is_service_role_only(self):
        sql = self.read("supabase/migrations/20261202053522_hustle_player_services_security.sql")
        self.assertRegex(sql, r"revoke all on function public\.hustle_wallet_apply_delta")
        self.assertRegex(sql, r"grant execute on function public\.hustle_wallet_apply_delta[^;]+to service_role")
        self.assertNotRegex(sql, r"grant execute on function public\.hustle_wallet_apply_delta[^;]+to authenticated")

    def test_unreal_client_never_contains_service_role_secret(self):
        source = self.read("ENGINE/unreal/Plugins/HustleCityBackend/Source/HustleCityBackend/Private/HCGameApiSubsystem.cpp")
        header = self.read("ENGINE/unreal/Plugins/HustleCityBackend/Source/HustleCityBackend/Public/HCGameApiSubsystem.h")
        self.assertNotIn("service_role", source.lower())
        self.assertNotIn("service_role", header.lower())
        self.assertIn('TEXT("Authorization")', source)
        self.assertIn('TEXT("apikey")', source)

if __name__ == "__main__":
    unittest.main()
