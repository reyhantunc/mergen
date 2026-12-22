"""Regression tests for the portable launcher; no live services are touched."""
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class LauncherTests(unittest.TestCase):
    def test_help_is_available_without_starting_services(self):
        result = subprocess.run(["bash", str(ROOT / "run.sh"), "--help"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("up", result.stdout)
        self.assertIn("down", result.stdout)
        self.assertIn("status", result.stdout)
        self.assertIn("logs", result.stdout)


    def test_missing_flutter_fails_before_creating_configuration(self):
        with tempfile.TemporaryDirectory() as folder:
            script = Path(folder) / "run.sh"
            shutil.copy2(ROOT / "run.sh", script)
            env = dict(os.environ, FLUTTER_BIN="/nonexistent/mergen-flutter")
            result = subprocess.run(["bash", str(script), "up"], env=env, capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("Flutter executable not found", result.stderr)
            self.assertFalse((Path(folder) / ".env").exists())


if __name__ == "__main__":
    unittest.main()
