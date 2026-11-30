import unittest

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


if __name__ == "__main__":
    unittest.main()
