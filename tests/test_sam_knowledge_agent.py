import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts import sam_knowledge_agent as ka


class KnowledgeAgentTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.db = Path(self.tmp.name) / "knowledge.sqlite3"
        self.patch = patch.object(ka, "DB", self.db)
        self.patch.start()
        ka.init()

    def tearDown(self):
        self.patch.stop()
        self.tmp.cleanup()

    def test_records_keep_approval_and_provenance(self):
        result = ka.add_record({
            "domain": "districts", "entity": "Information District",
            "statement": "No missions are authored for this district yet.",
            "record_type": "creator_decision", "approval_state": "approved",
            "source_title": "Hustle City design conversation"
        })
        found = ka.search("Information District missions")
        self.assertEqual(result["status"], "stored")
        self.assertEqual(found["results"][0]["record_id"], result["record_id"])
        self.assertEqual(found["results"][0]["approval_state"], "approved")

    def test_package_requires_explicit_fields(self):
        with self.assertRaises(ValueError):
            ka.create_package({"title": "Incomplete"})

    def test_package_blocks_unresolved_required_decisions(self):
        manifest = {
            "title": "World foundation slice", "objective": "Create world data model",
            "scope": ["world model"], "builder_instructions": ["Implement schema"],
            "qa_acceptance": ["Schema tests pass"],
            "unresolved_required_decisions": ["Creator must choose coordinate origin"]
        }
        with self.assertRaisesRegex(ValueError, "unresolved"):
            ka.create_package(manifest)

    def test_package_prerequisites_must_be_integrated(self):
        first = ka.create_package({
            "title": "A", "objective": "A", "scope": ["A"],
            "builder_instructions": ["A"], "qa_acceptance": ["A"]
        })
        second = {
            "title": "B", "objective": "B", "scope": ["B"],
            "builder_instructions": ["B"], "qa_acceptance": ["B"],
            "prerequisites": [first["package_id"]]
        }
        with self.assertRaisesRegex(ValueError, "not integrated"):
            ka.create_package(second)

    def test_agent_messages_are_persistent_and_addressed(self):
        msg = ka.send_message("knowledge", "builder", "readiness_request",
                              {"package_id": "HC-001"}, package_id="HC-001")
        inbox = ka.inbox("builder")
        self.assertEqual(inbox[0]["message_id"], msg["message_id"])
        ka.respond(msg["message_id"], "answered", {"ready": True})
        self.assertEqual(ka.inbox("builder"), [])


if __name__ == "__main__":
    unittest.main()
