import unittest
import tempfile
import threading
import time
from pathlib import Path
from unittest.mock import patch

from scripts import sam_super_agent as sam
from scripts.sam_super_agent import PipelineError, validate_patch


class PatchSafetyTests(unittest.TestCase):
    def test_accepts_allowlisted_shared_core_patch(self):
        patch = """diff --git a/SHARED_CORE/example.json b/SHARED_CORE/example.json
index 1111111..2222222 100644
--- a/SHARED_CORE/example.json
+++ b/SHARED_CORE/example.json
@@ -1 +1 @@
-{}
+{"ok": true}
"""
        self.assertEqual(validate_patch(patch), ["SHARED_CORE/example.json"])

    def test_rejects_runtime_and_workflow_paths(self):
        for path in ("scripts/sam_runtime.py", ".github/workflows/evil.yml",
                     "AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md"):
            patch = f"diff --git a/{path} b/{path}\n"
            with self.subTest(path=path), self.assertRaises(PipelineError):
                validate_patch(patch)

    def test_rejects_path_traversal(self):
        patch = """diff --git a/SHARED_CORE/../../outside.py b/SHARED_CORE/../../outside.py
"""
        with self.assertRaises(PipelineError):
            validate_patch(patch)

    def test_rejects_non_diff_model_output(self):
        with self.assertRaises(PipelineError):
            validate_patch("Here is the code you requested.")

    def test_rejects_empty_patch(self):
        with self.assertRaises(PipelineError):
            validate_patch("")


class SamSafetyGateTests(unittest.TestCase):
    def test_old_stop_request_is_cleared_for_new_session(self):
        with tempfile.TemporaryDirectory() as tmp:
            stop_file = Path(tmp) / "stop.requested"
            stop_file.write_text("previous session", encoding="utf-8")
            with patch.object(sam, "STOP", stop_file):
                sam.clear_stop_request()
            self.assertFalse(stop_file.exists())

    def test_release_review_never_pushes_to_main(self):
        with tempfile.TemporaryDirectory(dir=sam.ROOT / "tests") as tmp:
            folder = Path(tmp) / "worktree"
            folder.mkdir()
            with patch.object(sam, "LOGS", Path(tmp)), patch.object(sam, "model_json", return_value={
                "decision": "approve_for_creator_review", "risk": "low", "findings": "Checks look good."
            }), patch.object(sam, "git") as git_mock, patch.object(sam, "update") as update_mock:
                git_mock.return_value.stdout = ""
                result = sam.supervisor_integrate(
                    {"id": "HC-TEST", "task": "test"}, folder,
                    "sam/build-hc-test", {"decision": "pass"}, "context"
                )
            self.assertEqual(result, "creator_review")
            calls = [call.args for call in git_mock.call_args_list]
            self.assertIn(("push", "-u", "origin", "sam/build-hc-test"), calls)
            self.assertFalse(any("refs/heads/main" in args for args in calls))
            self.assertFalse(any(args and args[0] == "merge" for args in calls))
            update_mock.assert_called_once()
            self.assertEqual(update_mock.call_args.args[1], "creator_review")

    def test_model_requests_are_serialized(self):
        class Response:
            def __enter__(self): return self
            def __exit__(self, *args): return False
            def read(self): return b'{"message":{"content":"{\\"ok\\": true}"}}'

        active = 0
        maximum = 0
        guard = threading.Lock()
        errors = []
        def fake_urlopen(*args, **kwargs):
            nonlocal active, maximum
            with guard:
                active += 1
                maximum = max(maximum, active)
            time.sleep(0.03)
            with guard:
                active -= 1
            return Response()
        def invoke():
            try:
                sam.model_json("test", "system", "prompt")
            except Exception as exc:
                errors.append(exc)
        with patch.object(sam, "MODEL", "test-model"), patch.object(sam.urllib.request, "urlopen", side_effect=fake_urlopen):
            threads = [threading.Thread(target=invoke) for _ in range(4)]
            for thread in threads: thread.start()
            for thread in threads: thread.join()
        self.assertEqual(errors, [])
        self.assertEqual(maximum, 1)


class SamKnowledgeContextTests(unittest.TestCase):
    def test_task_context_uses_local_knowledge_index(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            knowledge_dir = root / "AI" / "KNOWLEDGE"
            knowledge_dir.mkdir(parents=True)
            (knowledge_dir / "HUSTLE_CITY_MASTER_CONTEXT.md").write_text("Approved Hustle City master context.", encoding="utf-8")
            retrieval = {"query": "vehicle traffic", "results": [{"document": "world/transport.md", "title": "Transport", "snippets": ["HIM routes"]}]}
            with patch.object(sam, "ROOT", root), patch("scripts.sam_knowledge_agent.index_docs") as index_docs, patch("scripts.sam_knowledge_agent.search", return_value=retrieval) as search:
                context = sam.read_context("vehicle traffic")
            index_docs.assert_called_once_with()
            search.assert_called_once_with("vehicle traffic", limit=10, approved_only=True)
            self.assertIn("Approved Hustle City master context.", context)
            self.assertIn("HIM routes", context)

if __name__ == "__main__":
    unittest.main()
