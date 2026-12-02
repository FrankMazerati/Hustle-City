import json
import os
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts.sam_runtime import Queue
import scripts.sam_supabase_bridge as bridge_module


class SupabaseBridgeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.queue = Queue(self.root / "sam.sqlite3")
        env = patch.dict(os.environ, {
            "SUPABASE_URL": "https://example.supabase.co",
            "SUPABASE_SERVICE_ROLE_KEY": "test-only-placeholder",
        })
        env.start()
        self.addCleanup(env.stop)
        self.bridge = bridge_module.SupabaseBridge(self.queue)

    def test_enqueue_only_accepts_proposal_job_types(self):
        with patch.object(self.bridge, "rpc", return_value="remote-id") as rpc:
            result = self.bridge.enqueue("event-proposal-01", "event_evaluation", None, {"event_key": "event-01"})
        self.assertEqual(result, "remote-id")
        self.assertEqual(rpc.call_args.args[0], "hustle_queue_runtime_job")
        with self.assertRaises(bridge_module.BridgeError):
            self.bridge.enqueue("memory-job-01", "memory_ingestion", None, {"memories": []})

    def test_pull_imports_agent_jobs_and_is_idempotent(self):
        jobs = [{
            "id": "remote-1", "job_key": "city-event-1",
            "job_type": "event_evaluation", "scope_id": None,
            "attempts": 1, "input_payload": {"event": "test"},
        }]
        with patch.object(self.bridge, "rpc", return_value=jobs):
            first = self.bridge.pull()
            second = self.bridge.pull()
        self.assertEqual(len(first), 1)
        self.assertEqual(second, [])
        self.assertEqual(self.queue.counts().get("queued"), 1)

    def test_memory_ingestion_is_not_claimed_by_local_agent(self):
        jobs = [{
            "id": "memory-1", "job_key": "npc-memory-1",
            "job_type": "memory_ingestion", "attempts": 1,
            "input_payload": {"memories": []},
        }]
        with patch.object(self.bridge, "rpc", return_value=jobs) as rpc:
            pulled = self.bridge.pull()
        self.assertEqual(pulled, [])
        rpc.assert_called_once()

    def test_push_waits_for_independent_qa(self):
        task_id = self.queue.enqueue("Proposal", "Evaluate an event")
        with self.queue.connect() as con:
            con.execute("INSERT INTO supabase_job_links(remote_job_id,attempt,local_task_id) VALUES(?,?,?)",
                        ("remote-2", 1, task_id))
        with patch.object(self.bridge, "rpc") as rpc:
            self.assertEqual(self.bridge.push(), [])
            rpc.assert_not_called()

    def test_push_only_submits_approved_artifact(self):
        artifact_dir = self.root / "AI" / "SAM" / "DELIVERABLES"
        artifact_dir.mkdir(parents=True)
        artifact = artifact_dir / "proposal.md"
        artifact.write_text("# QA-approved proposal\n", encoding="utf-8")
        old_root = bridge_module.ROOT
        bridge_module.ROOT = self.root
        self.addCleanup(setattr, bridge_module, "ROOT", old_root)

        task_id = self.queue.enqueue("Proposal", "Evaluate an event")
        with self.queue.connect() as con:
            con.execute("UPDATE tasks SET status='approved',output_path=? WHERE task_id=?",
                        ("AI/SAM/DELIVERABLES/proposal.md", task_id))
            con.execute("INSERT INTO supabase_job_links(remote_job_id,attempt,local_task_id) VALUES(?,?,?)",
                        ("remote-3", 1, task_id))
        with patch.object(self.bridge, "rpc", return_value=None) as rpc:
            result = self.bridge.push()
        self.assertEqual(result[0]["sync_status"], "submitted")
        args = rpc.call_args.args
        self.assertEqual(args[0], "hustle_finish_runtime_job")
        self.assertTrue(args[1]["p_success"])
        self.assertEqual(args[1]["p_result"]["qa_status"], "approved")
        self.assertIn("QA-approved proposal", args[1]["p_result"]["proposal_markdown"])

    def test_failed_local_task_is_returned_for_retry(self):
        task_id = self.queue.enqueue("Proposal", "Evaluate an event")
        self.queue.claim()
        self.queue.finish(task_id, "failed", error="Local model unavailable")
        with self.queue.connect() as con:
            con.execute("INSERT INTO supabase_job_links(remote_job_id,attempt,local_task_id) VALUES(?,?,?)",
                        ("remote-4", 1, task_id))
        with patch.object(self.bridge, "rpc", return_value=None) as rpc:
            result = self.bridge.push()
        self.assertEqual(result[0]["sync_status"], "failed")
        self.assertFalse(rpc.call_args.args[1]["p_success"])
        self.assertIn("Local model unavailable", rpc.call_args.args[1]["p_error"])


if __name__ == "__main__":
    unittest.main()
