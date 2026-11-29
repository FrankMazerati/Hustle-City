import copy
import json
import unittest
from pathlib import Path

from tools.shared_core.validate import validate_record


EXAMPLES = Path(__file__).parents[1] / "SHARED_CORE" / "examples"


class SharedCoreValidatorTests(unittest.TestCase):
    def load(self, name):
        return json.loads((EXAMPLES / name).read_text(encoding="utf-8"))

    def test_spatial_entity_example_is_valid(self):
        self.assertEqual(validate_record(self.load("spatial-entity.example.json")), [])

    def test_asset_manifest_example_is_valid(self):
        self.assertEqual(validate_record(self.load("asset-manifest-entry.example.json")), [])

    def test_content_registry_example_is_valid(self):
        self.assertEqual(validate_record(self.load("content-registry.example.json")), [])

    def test_rejects_non_meter_spatial_units(self):
        record = self.load("spatial-entity.example.json")
        record["units"]["distance"] = "feet"
        self.assertTrue(any("meters" in error for error in validate_record(record)))

    def test_rejects_zero_scale(self):
        record = self.load("spatial-entity.example.json")
        record["transform"]["scale"]["z"] = 0
        self.assertTrue(any("greater than zero" in error for error in validate_record(record)))

    def test_rejects_missing_asset_provenance(self):
        record = self.load("asset-manifest-entry.example.json")
        del record["license"]["license_id"]
        self.assertTrue(any("license_id" in error for error in validate_record(record)))

    def test_rejects_duplicate_content_ids(self):
        record = self.load("content-registry.example.json")
        record["entries"].append(copy.deepcopy(record["entries"][0]))
        self.assertTrue(any("duplicate content ID" in error for error in validate_record(record)))

    def test_rejects_unknown_record_type(self):
        self.assertTrue(validate_record({"record_type": "unrecognized"}))


if __name__ == "__main__":
    unittest.main()
