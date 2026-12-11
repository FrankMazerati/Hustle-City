import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "SHARED_CORE" / "content" / "npc_conversation_system_v1.json"
SCHEMA = ROOT / "SHARED_CORE" / "schemas" / "npc-conversation-system.schema.json"
DOC = ROOT / "AI" / "KNOWLEDGE" / "NPC_RELATIONSHIP_GROWTH_AND_SOCIAL_BOUNDARIES.md"


class NpcConversationSystemTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.config = json.loads(CONFIG.read_text(encoding="utf-8"))
        cls.schema = json.loads(SCHEMA.read_text(encoding="utf-8"))
        cls.doc = DOC.read_text(encoding="utf-8")

    def test_config_matches_core_schema_contract(self):
        self.assertEqual(self.config["schema_version"], "1.0.0")
        self.assertEqual(self.config["system_id"], "hustle_city_npc_relationship_dialogue_v1")
        self.assertEqual(self.config["dialogue_runtime_mode"], "authored_deterministic_only")
        self.assertFalse(self.config["generative_ai_dialogue_enabled"])
        self.assertEqual(self.schema["properties"]["generative_ai_dialogue_enabled"]["const"], False)

    def test_relationship_dimensions_are_independent_and_bounded(self):
        dimensions = {item["key"]: item for item in self.config["relationship_dimensions"]}
        expected = {"familiarity", "trust", "respect", "comfort", "friendship", "affection"}
        self.assertTrue(expected.issubset(dimensions))
        for item in dimensions.values():
            self.assertEqual(item["min"], 0)
            self.assertEqual(item["max"], 100)

    def test_relationship_and_personal_growth_are_defined(self):
        self.assertGreaterEqual(len(self.config["relationship_stages"]), 6)
        self.assertIn("communication_confidence", self.config["growth_tracks"])
        self.assertTrue(self.config["relationship_event_rules"]["relationship_dimensions_update_independently"])

    def test_variation_target_is_combinatorial_not_false_script_count(self):
        target = self.config["variation_target"]
        self.assertGreaterEqual(target["minimum_distinguishable_combinations"], 100000)
        self.assertEqual(target["target_type"], "eligible_combinations")
        self.assertFalse(target["counts_unique_handwritten_scripts"])
        self.assertFalse(self.config["implementation_status"]["100k_coverage_verified"])

    def test_no_hit_button_or_ordinary_combat_escalation(self):
        behavior = self.config["obstruction_behavior"]
        self.assertFalse(behavior["player_hit_button_required"])
        self.assertFalse(behavior["ordinary_conflict_uses_combat"])
        self.assertIn("attempt_reroute", behavior["states"])
        self.assertIn("disengage", behavior["states"])
        self.assertTrue(behavior["rules"]["bounded_retry_count"])
        self.assertTrue(behavior["rules"]["no_endless_dialogue_loop"])

    def test_dialogue_is_authored_and_voice_input_cannot_generate_replies(self):
        voice = self.config["voice_input"]
        self.assertFalse(voice["enabled_by_default"])
        self.assertTrue(voice["npc_responses_remain_authored"])
        self.assertIn("authored_line_pools", self.config["variation_methods"])

    def test_design_document_covers_example_and_acceptance(self):
        self.assertIn("What the fuck you doing in this game?", self.doc)
        self.assertIn("Man, what's your problem?", self.doc)
        self.assertIn("100,000", self.doc)
        self.assertIn("Acceptance tests", self.doc)


if __name__ == "__main__":
    unittest.main()
