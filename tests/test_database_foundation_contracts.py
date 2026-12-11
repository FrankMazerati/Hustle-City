import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class DatabaseFoundationContracts(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_world_intelligence_schemas_are_valid_json(self):
        paths = [
            "schemas/knowledge-claim.schema.json",
            "schemas/npc-memory.schema.json",
            "schemas/player-decision.schema.json",
            "schemas/player-discovery.schema.json",
            "schemas/relationship.schema.json",
            "schemas/world-event.schema.json",
            "schemas/world-scope.schema.json",
        ]
        for path in paths:
            with self.subTest(path=path):
                schema = json.loads(self.read(path))
                self.assertEqual(schema["$schema"], "https://json-schema.org/draft/2020-12/schema")
                self.assertTrue(schema.get("type") == "object" or isinstance(schema.get("oneOf"), list))

    def test_foundation_seeds_current_twelve_district_names(self):
        sql = self.read("supabase/migrations/20261202053041_hustle_city_foundation.sql")
        for value in (
            "('industrial','Industrial',10)",
            "('information','Information',11)",
            "('twelve','TWELVE',12)",
        ):
            self.assertIn(value, sql)
        self.assertNotIn("('financial','Financial',10)", sql)
        self.assertNotIn("('police','Police',12)", sql)

    def test_forward_migration_renames_existing_records_without_replacing_ids(self):
        sql = self.read("supabase/migrations/20261210235630_align_hustle_city_canonical_districts.sql")
        self.assertIn("set slug='information', name='Information'", sql)
        self.assertIn("set slug='twelve', name='TWELVE'", sql)
        self.assertIn("set scope_key='district:information'", sql)
        self.assertIn("set scope_key='district:twelve'", sql)
        self.assertNotIn("delete from public.districts", sql)

    def test_deployment_documentation_matches_verified_live_state(self):
        doc = self.read("docs/database/DEPLOYMENT_STATUS.md")
        self.assertIn("106 application tables", doc)
        self.assertIn("106/106 tables", doc)
        self.assertIn("23 migrations recorded", doc)
        self.assertIn("Information", doc)
        self.assertIn("TWELVE", doc)
        self.assertNotIn("Financial, and Police", doc)

if __name__ == "__main__":
    unittest.main()
