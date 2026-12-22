import tempfile, unittest
from pathlib import Path
from Scripts.sam_runtime import Queue, SamError, select_model, MODEL_PROFILES

class SamQueueTests(unittest.TestCase):
    def test_queue_persists_and_claims_high_priority_first(self):
        with tempfile.TemporaryDirectory() as d:
            q=Queue(Path(d)/'sam.db')
            low=q.enqueue('low','do low',100); high=q.enqueue('high','do high',1)
            claimed=q.claim(); self.assertEqual(claimed['task_id'],high)
            self.assertEqual({x['task_id']:x['status'] for x in q.list()}[high],'running')
            self.assertEqual(q.claim()['task_id'],low)
    def test_qa_gate_blocks_next_task_until_approved(self):
        with tempfile.TemporaryDirectory() as d:
            q=Queue(Path(d)/'sam.db'); first=q.enqueue('first','do first'); second=q.enqueue('second','do second')
            q.claim(); q.finish(first,'qa_pending','deliverable.md')
            self.assertIsNone(q.claim())
            q.review(first,'approved')
            self.assertEqual(q.claim()['task_id'],second)
    def test_rework_returns_task_with_feedback(self):
        with tempfile.TemporaryDirectory() as d:
            q=Queue(Path(d)/'sam.db'); tid=q.enqueue('task','build it')
            q.claim(); q.finish(tid,'qa_pending','draft.md'); q.review(tid,'rework','Add missing test.')
            row=q.list()[0]; self.assertEqual(row['status'],'queued'); self.assertIn('Add missing test.',row['instructions'])
    def test_finish_requires_running_task(self):
        with tempfile.TemporaryDirectory() as d:
            q=Queue(Path(d)/'sam.db'); tid=q.enqueue('task','do it')
            with self.assertRaises(SamError): q.finish(tid,'qa_pending')
            q.claim(); q.finish(tid,'qa_pending','out.md')
            self.assertEqual(q.list()[0]['status'],'qa_pending')
    def test_rejects_empty_and_oversized_tasks(self):
        with tempfile.TemporaryDirectory() as d:
            q=Queue(Path(d)/'sam.db')
            with self.assertRaises(SamError): q.enqueue('','')
            with self.assertRaises(SamError): q.enqueue('x','a'*8001)

class SamModelRouterTests(unittest.TestCase):
    def test_three_roles_map_to_three_installed_models(self):
        expected={'primary':'qwen3.8:27b','review':'gemma4:12b','fast':'qwen3.5:4b'}
        self.assertEqual({role:select_model(role) for role in expected},expected)
        self.assertEqual(set(expected.values()),set(MODEL_PROFILES.values()))

    def test_model_selection_rejects_missing_installed_model(self):
        with self.assertRaises(SamError):
            select_model('review',available={'qwen3.8:27b','qwen3.5:4b'})

    def test_model_selection_rejects_unknown_role(self):
        with self.assertRaises(SamError):
            select_model('unknown')

if __name__=='__main__': unittest.main()
