"""Deployment policy tests use explicitly synthetic metadata, never a live rollout."""
import importlib.util
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("cd_policy.py")
SHA = "a" * 40


def load_policy():
    spec = importlib.util.spec_from_file_location("cd_policy", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def manifest():
    return {
        "schema_version": 1, "repository": "reyhantunc/mergen", "commit": SHA,
        "ci_run_id": 123, "api_image": "mergen-api:" + SHA,
        "web_image": "mergen-web:" + SHA,
        "files": {"images.tar.gz": "b" * 64, "migrations.sql": "c" * 64},
    }


class ManifestTests(unittest.TestCase):
    def test_valid_bundle_is_bound_to_repository_commit_and_ci_run(self):
        self.assertTrue(SCRIPT.is_file(), "Deployment policy implementation is missing")
        result = load_policy().validate_manifest(manifest())
        self.assertEqual(result["commit"], SHA)
        self.assertEqual(result["ci_run_id"], 123)

    def test_rejects_noninteger_schema_image_injection_and_unexpected_paths(self):
        from copy import deepcopy
        policy = load_policy()
        for key, value in (("schema_version", True), ("commit", "main"),
                           ("repository", "fork/mergen"), ("ci_run_id", True),
                           ("api_image", "mergen-api:latest; command"),
                           ("files", {"../../outside": "a" * 64})):
            data = deepcopy(manifest())
            data[key] = value
            with self.subTest(key=key), self.assertRaises(ValueError):
                policy.validate_manifest(data)


def runs_and_release():
    common = {"head_sha": SHA, "head_branch": "main", "status": "completed",
              "conclusion": "success", "run_attempt": 1,
              "head_repository": {"full_name": "reyhantunc/mergen"}}
    ci = dict(common, id=123, event="push", path=".github/workflows/ci.yml")
    cd = dict(common, id=456, event="workflow_dispatch", path=".github/workflows/deploy.yml")
    release = {"id": 789, "tag_name": "mergen-deploy-456", "target_commitish": SHA,
               "draft": False, "prerelease": False, "author": {"login": "github-actions[bot]"}}
    reviews = [{"state": "approved", "user": {"id": 108273828},
                "environments": [{"name": "production"}]}]
    return release, cd, ci, reviews


class ApprovalTests(unittest.TestCase):
    def test_only_explicitly_approved_successful_main_deployment_is_accepted(self):
        policy = load_policy()
        self.assertTrue(callable(getattr(policy, "validate_approval", None)), "Approval validation is missing")
        release, cd, ci, reviews = runs_and_release()
        self.assertEqual(policy.validate_approval(release, cd, ci, reviews, manifest(), SHA), SHA)


    def test_rejects_fork_pr_failure_stale_commit_and_missing_owner_approval(self):
        from copy import deepcopy
        policy = load_policy()
        base = runs_and_release()
        mutations = [
            (1, "event", "pull_request"), (1, "conclusion", "failure"),
            (1, "head_branch", "feature"), (1, "run_attempt", 2),
            (2, "event", "pull_request"), (2, "conclusion", "failure"),
            (2, "head_repository", {"full_name": "fork/mergen"}),
            (0, "tag_name", "mergen-deploy-999"),
            (0, "target_commitish", "main"),
            (0, "author", {"login": "someone"}),
        ]
        for index, key, value in mutations:
            with self.subTest(key=key, value=value):
                args = deepcopy(base)
                args[index][key] = value
                with self.assertRaises(ValueError):
                    policy.validate_approval(*args, manifest(), SHA)
        for reviews in ([], [{"state": "approved", "user": {"id": 9}, "environments": [{"name": "production"}]}],
                        [{"state": "rejected", "user": {"id": 108273828}, "environments": [{"name": "production"}]}]):
            with self.subTest(reviews=reviews), self.assertRaises(ValueError):
                policy.validate_approval(*base[:3], reviews, manifest(), SHA)
        with self.assertRaises(ValueError):
            policy.validate_approval(*base, manifest(), "d" * 40)


class PatchTests(unittest.TestCase):
    def test_patch_changes_only_named_images_and_keeps_rollback_images(self):
        policy = load_policy()
        self.assertTrue(callable(getattr(policy, "deployment_patches", None)), "Safe rollout planning is missing")
        api = {"metadata": {"name": "mergen-api", "namespace": "mergen"},
               "spec": {"template": {"spec": {
                   "containers": [{"name": "api", "image": "mergen-api:old", "envFrom": [{"secretRef": {"name": "kept"}}]}],
                   "initContainers": [{"name": "migrate", "image": "mergen-api:old"}]}}}}
        web = {"metadata": {"name": "mergen-web", "namespace": "mergen"},
               "spec": {"template": {"spec": {"containers": [{"name": "web", "image": "mergen-web:old"}]}}}}
        patches = policy.deployment_patches(api, web, manifest())
        self.assertEqual(set(patches), {"mergen-api", "mergen-web"})
        planned = patches["mergen-api"]["forward"]["spec"]["template"]["spec"]
        self.assertEqual(planned["containers"], [{"name": "api", "image": "mergen-api:" + SHA}])
        self.assertEqual(planned["initContainers"], [{"name": "migrate", "image": "mergen-api:" + SHA}])
        old = patches["mergen-api"]["rollback"]["spec"]["template"]["spec"]
        self.assertEqual(old["containers"][0]["image"], "mergen-api:old")
        self.assertEqual(api["spec"]["template"]["spec"]["containers"][0]["image"], "mergen-api:old")


class BundleTests(unittest.TestCase):
    def test_bundle_checks_real_file_digests_sql_and_exact_image_tags(self):
        import hashlib
        import io
        import json
        import tarfile
        import tempfile
        policy = load_policy()
        self.assertTrue(callable(getattr(policy, "verify_bundle", None)), "Bundle verification is missing")
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            data = manifest()
            with tarfile.open(root / "images.tar.gz", "w:gz") as archive:
                raw = json.dumps([{"RepoTags": [data["api_image"]], "Config": "config.json", "Layers": ["layer.tar"]},
                                  {"RepoTags": [data["web_image"]], "Config": "config.json", "Layers": ["layer.tar"]}]).encode()
                for name, body in (("manifest.json", raw), ("config.json", b'{"os":"linux","architecture":"amd64"}'), ("layer.tar", b"unit-test-layer")):
                    entry = tarfile.TarInfo(name)
                    entry.size = len(body)
                    archive.addfile(entry, io.BytesIO(body))
            (root / "migrations.sql").write_text("CREATE TABLE Sample (Id integer);\n")
            for name in data["files"]:
                data["files"][name] = hashlib.sha256((root / name).read_bytes()).hexdigest()
            policy.verify_bundle(root, data)
            (root / "migrations.sql").write_text("DROP TABLE Sample;\n")
            with self.assertRaises(ValueError):
                policy.verify_bundle(root, data)
            data["files"]["migrations.sql"] = hashlib.sha256((root / "migrations.sql").read_bytes()).hexdigest()
            with self.assertRaises(ValueError):
                policy.verify_bundle(root, data)


    def test_hybrid_oci_metadata_cannot_override_validated_docker_tags(self):
        import hashlib
        import io
        import json
        import tarfile
        import tempfile
        policy = load_policy()
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            data = manifest()
            entries = {"manifest.json": json.dumps([{"RepoTags": [data["api_image"]]},
                                                   {"RepoTags": [data["web_image"]]}]).encode(),
                       "oci-layout": b'{"imageLayoutVersion":"1.0.0"}',
                       "index.json": b'{"schemaVersion":2,"manifests":[]}'}
            with tarfile.open(root / "images.tar.gz", "w:gz") as archive:
                for name, raw in entries.items():
                    member = tarfile.TarInfo(name)
                    member.size = len(raw)
                    archive.addfile(member, io.BytesIO(raw))
            (root / "migrations.sql").write_text("CREATE TABLE Sample (Id integer);")
            for name in data["files"]:
                data["files"][name] = hashlib.sha256((root / name).read_bytes()).hexdigest()
            with self.assertRaises(ValueError):
                policy.verify_bundle(root, data)


if __name__ == "__main__":
    unittest.main()
