import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts import sam_manual_session as sam


class FakeResponse:
    def __init__(self, payload):
        self.payload = payload
    def __enter__(self):
        return self
    def __exit__(self, *args):
        return False
    def read(self):
        return json.dumps(self.payload).encode("utf-8")


class SamManualSessionTests(unittest.TestCase):
    def test_prompt_identifies_single_agent_and_read_only_limit(self):
        prompt = sam.build_prompt("Build a task plan", "PROJECT FACT")
        self.assertIn("single Hustle City Super Agent", prompt)
        self.assertIn("session is read-only", prompt)
        self.assertIn("PROJECT FACT", prompt)
        self.assertIn("Wrong-for-Wrong", prompt)

    def test_provider_uses_header_for_key_and_returns_text(self):
        seen = {}
        def fake_open(request, timeout):
            seen["header"] = request.get_header("X-goog-api-key")
            seen["timeout"] = timeout
            return FakeResponse({"candidates": [{"content": {"parts": [{"text": "SAM result"}]}}]})
        result = sam.call_gemini("prompt", "test-secret", opener=fake_open)
        self.assertEqual(result, "SAM result")
        self.assertEqual(seen["header"], "test-secret")
        self.assertEqual(seen["timeout"], 180)

    def test_session_record_is_noncanonical_and_persisted(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = sam.write_session("Test task", "Draft output", ["context.md"], Path(tmp))
            text = path.read_text(encoding="utf-8")
            self.assertIn("not approved canon", text)
            self.assertIn("Draft output", text)
            self.assertIn("context.md", text)
            self.assertTrue(path.exists())


if __name__ == "__main__":
    unittest.main()
