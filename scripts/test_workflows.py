"""Guardrails for this repository's deployment workflow."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class WorkflowTests(unittest.TestCase):
    def test_deployment_is_manual_main_only_and_production_gated(self):
        path = ROOT / ".github/workflows/deploy.yml"
        self.assertTrue(path.is_file(), "The approval-gated deployment workflow is missing")
        text = path.read_text()
        self.assertIn("workflow_dispatch:", text)
        self.assertIn("github.ref == 'refs/heads/main'", text)
        self.assertIn("environment:\n      name: production", text)
        self.assertNotIn("self-hosted", text)
        self.assertNotIn("pull_request_target:", text)
        self.assertNotIn("workflow_run:", text)


if __name__ == "__main__":
    unittest.main()
