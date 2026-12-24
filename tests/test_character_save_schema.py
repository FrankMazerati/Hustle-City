from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCHEMA_PATH = ROOT / "SHARED_CORE" / "schemas" / "character-save.schema.json"


class CharacterSaveSchemaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.schema = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))

    def test_schema_is_valid_json_and_versioned(self):
        self.assertEqual(
            self.schema["$schema"],
            "https://json-schema.org/draft/2020-12/schema",
        )
        self.assertEqual(self.schema["properties"]["save_version"]["const"], "1.0.0")

    def test_player_and_npc_character_kinds_are_supported(self):
        self.assertEqual(
            set(self.schema["properties"]["character_kind"]["enum"]),
            {"player", "npc", "contact"},
        )

    def test_age_floor_is_fourteen(self):
        self.assertEqual(self.schema["properties"]["age"]["minimum"], 14)

    def test_heritage_descriptors_are_separate_from_appearance(self):
        self.assertIn("heritage_descriptors", self.schema["properties"])
        self.assertIn("appearance", self.schema["properties"])
        self.assertNotIn(
            "skin_tone_id",
            self.schema["properties"]["heritage_descriptors"],
        )

    def test_creator_preview_controls_do_not_overwrite_gameplay_swagger(self):
        self.assertIn("swagger_preview", self.schema["properties"])
        self.assertIn("gameplay", self.schema["properties"])
        preview = self.schema["properties"]["swagger_preview"]["properties"]
        gameplay = self.schema["properties"]["gameplay"]["properties"]
        self.assertIn("confidence", preview)
        self.assertIn("movement_intensity", preview)
        self.assertIn("swagger_score", gameplay)

    def test_wardrobe_records_model_and_material_variants(self):
        item = self.schema["properties"]["wardrobe"]["properties"]["equipped_items"]["items"]["properties"]
        self.assertIn("model_id", item)
        self.assertIn("colorway_id", item)
        self.assertIn("material_variant_id", item)


if __name__ == "__main__":
    unittest.main()
