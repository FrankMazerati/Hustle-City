from __future__ import annotations

import json
import unittest
from jsonschema import Draft202012Validator
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONFIG_PATH = ROOT / "SHARED_CORE" / "content" / "character_creator_v1.json"
SCHEMA_PATH = ROOT / "SHARED_CORE" / "schemas" / "character-creator.schema.json"


class CharacterCreatorConfigTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.config = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
        cls.schema = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))

    def test_configuration_validates_against_complete_json_schema(self):
        Draft202012Validator.check_schema(self.schema)
        Draft202012Validator(self.schema).validate(self.config)
        self.assertEqual(self.config["schema_version"], "1.0.0")

    def test_character_save_schema_is_valid_and_accepts_minimal_player_record(self):
        save_schema = json.loads((ROOT / "SHARED_CORE" / "schemas" / "character-save.schema.json").read_text(encoding="utf-8"))
        Draft202012Validator.check_schema(save_schema)
        sample = {
            "save_version": "1.0.0",
            "character_id": "test-player-001",
            "character_kind": "player",
            "age": 21,
            "presentation": "male",
            "appearance": {"body": {}, "face": {}, "hair": {}},
            "wardrobe": {"equipped_items": []},
            "swagger_preview": {"style_id": "Street Swagger", "confidence": 50, "movement_intensity": 65}
        }
        Draft202012Validator(save_schema).validate(sample)
        sample["age"] = 13
        self.assertFalse(Draft202012Validator(save_schema).is_valid(sample))

    def test_age_floor_and_minor_profile(self):
        self.assertEqual(self.config["minimum_age"], 14)
        self.assertEqual(self.config["age_policy"]["minimum_age"], 14)
        self.assertEqual(self.config["age_policy"]["minor_age_maximum"], 17)
        self.assertEqual(self.config["age_policy"]["minor_content_profile"], "age_appropriate_nonsexualized")

    def test_original_editable_starter_presets_are_present(self):
        presets = self.config["starter_presets"]
        self.assertEqual({p["gender_presentation"] for p in presets}, {"male", "female"})
        self.assertEqual(len(presets), 2)
        self.assertTrue(all(p["editable"] for p in presets))
        self.assertTrue(all(p["mesh_asset_id"] is None for p in presets),
                        "Do not claim production meshes exist before asset import.")

    def test_heritage_is_searchable_mixable_and_never_locks_appearance(self):
        selector = self.config["heritage_selector"]
        self.assertTrue(selector["search_enabled"])
        self.assertTrue(selector["multi_select"])
        self.assertTrue(selector["custom_option"])
        self.assertTrue(selector["appearance_is_user_adjustable"])
        self.assertIn(["Black", "Dominican"], selector["example_combinations"])
        self.assertIn(["Black", "Puerto Rican"], selector["example_combinations"])
        self.assertIn(["Black", "Asian"], selector["example_combinations"])

    def test_creator_confidence_is_separate_from_gameplay_swagger(self):
        confidence = self.config["confidence"]
        self.assertEqual((confidence["minimum"], confidence["maximum"]), (0, 100))
        self.assertTrue(confidence["separate_from_gameplay_swagger"])
        self.assertTrue(self.config["movement_intensity"]["default"] != confidence["default"]
                        or self.config["movement_intensity"]["separate_from_confidence"])

    def test_required_preview_controls_exist(self):
        controls = set(self.config["preview_controls"])
        self.assertTrue({"orbit_360", "zoom", "idle", "walk", "run", "swagger_walk"} <= controls)

    def test_signature_starter_outfit_direction_is_documented(self):
        brief = (ROOT / "docs" / "implementation" / "CHARACTER_CREATOR_STUDIO_V1.md").read_text(encoding="utf-8")
        self.assertIn("fitted cropped fashion top", brief)
        self.assertIn("pink and baby blue", brief)
        self.assertIn("do not substitute a jacket", brief)


if __name__ == "__main__":
    unittest.main()
