"""Control-flow regression tests; the injected executor never touches Kubernetes."""
import importlib.util
import json
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("cd_agent.py")


class RolloutTests(unittest.TestCase):
    def test_failed_health_check_rolls_back_web_and_api_images(self):
        self.assertTrue(SCRIPT.is_file(), "The local deployment agent is missing")
        spec = importlib.util.spec_from_file_location("cd_agent", SCRIPT)
        agent = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(agent)
        calls = []
        patches = {name: {"forward": {"image": "new"}, "rollback": {"image": "old"}}
                   for name in ("mergen-api", "mergen-web")}
        def kube(*args):
            calls.append(args)
        attempts = []
        def probe():
            attempts.append(1)
            if len(attempts) == 1:
                raise RuntimeError("test fixture: new application is unhealthy")
        with self.assertRaises(RuntimeError):
            agent.rollout(patches, kube, probe)
        updates = [(c[2], json.loads(c[-1])["image"]) for c in calls if c[0] == "patch"]
        self.assertEqual(updates, [("mergen-api", "new"), ("mergen-web", "new"),
                                  ("mergen-web", "old"), ("mergen-api", "old")])
        self.assertEqual(len(attempts), 2)


    def test_check_mode_and_bundle_verification_are_explicit_cli_options(self):
        import subprocess
        import sys
        result = subprocess.run([sys.executable, str(SCRIPT), "--help"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("--check", result.stdout)
        self.assertIn("--verify-bundle", result.stdout)


    def test_attempt_is_recorded_before_import_stage_failure(self):
        import tempfile
        spec = importlib.util.spec_from_file_location("cd_agent", SCRIPT)
        agent = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(agent)
        self.assertTrue(callable(getattr(agent, "run_attempt", None)), "Durable attempt boundary is missing")
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "state.json"
            def fail_import():
                on_disk = json.loads(path.read_text())
                self.assertEqual(on_disk["last_attempt_release_id"], 789)
                raise RuntimeError("unit fixture: import failed")
            with self.assertRaises(RuntimeError):
                agent.run_attempt(path, {}, {"id": 789, "tag_name": "mergen-deploy-456"},
                                  {"commit": "a" * 40}, fail_import)
            saved = json.loads(path.read_text())
            self.assertEqual(saved["status"], "failed")
            self.assertEqual(saved["last_attempt_release_id"], 789)


    def test_readback_divergence_is_inside_rollback_boundary(self):
        spec = importlib.util.spec_from_file_location("cd_agent", SCRIPT)
        agent = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(agent)
        calls = []
        patches = {name: {"forward": {"image": "new"}, "rollback": {"image": "old"}}
                   for name in ("mergen-api", "mergen-web")}
        def divergence():
            raise RuntimeError("unit fixture: unexpected live image")
        with self.assertRaises(RuntimeError):
            agent.rollout(patches, lambda *args: calls.append(args), lambda: None, verify=divergence)
        updates = [(c[2], json.loads(c[-1])["image"]) for c in calls if c[0] == "patch"]
        self.assertEqual(updates[-2:], [("mergen-web", "old"), ("mergen-api", "old")])


    def test_image_import_decompresses_tar_and_removes_temporary_file(self):
        import gzip
        import tempfile
        spec = importlib.util.spec_from_file_location("cd_agent", SCRIPT)
        agent = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(agent)
        self.assertTrue(callable(getattr(agent, "import_images", None)), "Explicit tar decompression is missing")
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "images.tar.gz"
            raw = b"unit-test-archive-bytes"
            with gzip.open(path, "wb") as output:
                output.write(raw)
            observed = []
            def execute(command, **kwargs):
                imported = Path(command[-1])
                self.assertEqual(imported.read_bytes(), raw)
                self.assertNotEqual(imported, path)
                observed.append(imported)
            agent.import_images(path, executor=execute)
            self.assertEqual(len(observed), 1)
            self.assertFalse(observed[0].exists())


if __name__ == "__main__":
    unittest.main()
