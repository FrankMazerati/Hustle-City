"""Portable contract tests for Hustle City's initial world-coordinate foundation."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WORLD = ROOT / "SHARED_CORE" / "world"
SCHEMAS = ROOT / "SHARED_CORE" / "schemas"

class WorldFoundationContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.coordinates = json.loads((WORLD / "hustle-city-coordinate-system.v1.json").read_text())
        cls.registry = json.loads((WORLD / "hustle-city-location-registry.v1.json").read_text())
        cls.coordinate_schema = json.loads((SCHEMAS / "world-coordinate-system.schema.json").read_text())
        cls.location_schema = json.loads((SCHEMAS / "world-location-registry.schema.json").read_text())

    def test_schema_documents_are_valid_json_schema_documents(self):
        for schema in (self.coordinate_schema, self.location_schema):
            self.assertEqual(schema["$schema"], "https://json-schema.org/draft/2020-12/schema")
            self.assertEqual(schema["type"], "object")

    def test_creator_confirmed_map_orientation_is_preserved(self):
        self.assertEqual(
            self.coordinates["map_orientation"],
            {
                "top": "west", "right": "north", "bottom": "east", "left": "south",
                "status": "creator_confirmed",
                "notes": "Established map presentation orientation. Kept separate from numeric world-axis mapping."
            },
        )

    def test_world_axis_mapping_remains_explicitly_unassigned(self):
        frame = self.coordinates["world_frame"]
        self.assertEqual(frame["origin_policy"], "pending")
        self.assertEqual(frame["handedness"], "pending")
        self.assertEqual(frame["vertical_axis"], "z")
        self.assertEqual(frame["engine_mapping"]["status"], "unassigned")

    def test_all_twelve_established_districts_are_seeded_once(self):
        districts = [item for item in self.registry["locations"] if item["type"] == "district"]
        expected = {
            "Entertainment", "Downtown", "Hustle", "Trappa", "Transportation", "Swagger",
            "Diamond", "Medical", "After Hours", "Industrial", "Information", "TWELVE",
        }
        self.assertEqual({item["name"] for item in districts}, expected)
        self.assertEqual(len(districts), 12)

    def test_location_ids_are_unique_and_parents_resolve(self):
        locations = self.registry["locations"]
        by_id = {item["id"]: item for item in locations}
        self.assertEqual(len(by_id), len(locations))
        for item in locations:
            parent_id = item.get("parent_id")
            if parent_id:
                self.assertIn(parent_id, by_id)

    def test_district_placement_is_not_fabricated(self):
        districts = [item for item in self.registry["locations"] if item["type"] == "district"]
        self.assertTrue(all(item["placement_status"] == "unplaced" for item in districts))
        self.assertTrue(all("position" not in item for item in districts))

    def test_all_locations_are_under_city_root(self):
        for item in self.registry["locations"]:
            if item["type"] != "city":
                self.assertEqual(item["parent_id"], self.registry["city_id"])

if __name__ == "__main__":
    unittest.main()
