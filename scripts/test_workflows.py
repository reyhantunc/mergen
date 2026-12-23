"""Guardrails for this repository's deployment workflow."""
import unittest
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class WorkflowTests(unittest.TestCase):
    def test_ci_selector_avoids_server_completed_filter_and_checks_status_locally(self):
        text = (ROOT / '.github/workflows/deploy.yml').read_text()
        self.assertNotIn('&status=completed', text)
        self.assertIn('.status == "completed"', text)

    def test_ci_selector_rejects_incomplete_and_wrong_identity_runs(self):
        text = (ROOT / '.github/workflows/deploy.yml').read_text()
        match = re.search(r"jq -r --arg sha .*? '\n(.*?)'\)", text, re.S)
        self.assertIsNotNone(match, 'The real workflow selector is missing')
        valid = {'id': 11, 'head_sha': 'a' * 40, 'head_branch': 'main',
                 'head_repository': {'full_name': 'reyhantunc/mergen'},
                 'path': '.github/workflows/ci.yml', 'status': 'completed',
                 'conclusion': 'success', 'event': 'push'}
        invalid = [dict(valid, id=20 + index, **change) for index, change in enumerate([
            {'status': 'in_progress'}, {'conclusion': 'failure'},
            {'head_sha': 'b' * 40}, {'head_branch': 'other'},
            {'head_repository': {'full_name': 'other/mergen'}},
            {'path': '.github/workflows/other.yml'}, {'event': 'pull_request'},
        ])]
        def select(runs):
            return subprocess.run(
                ['jq', '-r', '--arg', 'sha', 'a' * 40, '--arg', 'repo',
                 'reyhantunc/mergen', match.group(1)],
                input=json.dumps({'workflow_runs': runs}), text=True,
                capture_output=True, check=True).stdout.strip()
        self.assertEqual('11', select([valid, *invalid]))
        self.assertEqual('', select(invalid))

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
