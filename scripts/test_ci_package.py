"""Release packaging checks use isolated temporary fixtures, never live services."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import io
import tarfile

SCRIPT = Path(__file__).with_name("ci_package.py")
COMMIT = "44c0d18971f283aa4b8ccbebd9411f6a5900188a"


class PackageTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "images.tar.gz").write_bytes(b"unit-test image archive fixture\n")
        (self.root / "migrations.sql").write_text("CREATE TABLE example (id integer);\n", encoding="utf-8")

    def invoke(self, *args):
        return subprocess.run([sys.executable, str(SCRIPT), *args], text=True, capture_output=True)

    def manifest(self, commit=COMMIT, run_id="12345"):
        return self.invoke("manifest", "--directory", str(self.root), "--commit", commit, "--run-id", run_id)

    def test_rejects_destructive_sql_even_with_comments_and_mixed_case(self):
        statements = [
            "DROP TABLE example;", "truncate example;", "DELETE FROM example;",
            "ALTER TABLE example ALTER COLUMN id TYPE bigint;",
            "DeLeTe\n/* hidden separation */ FROM example;",
            "ALTER TABLE example ALTER /* comment */ COLUMN id TYPE bigint;",
            "SELECT 'safe'; -- harmless\nDrOp INDEX example;",
        ]
        for sql in statements:
            with self.subTest(sql=sql):
                (self.root / "migrations.sql").write_text(sql, encoding="utf-8")
                result = self.manifest()
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("destructive SQL", result.stderr)
                self.assertFalse((self.root / "manifest.json").exists())

    def test_rejects_invalid_release_identity(self):
        for commit, run_id in [("main", "123"), (COMMIT[:-1], "123"),
                               (COMMIT.upper(), "123"), ("/" * 40, "123"),
                               (COMMIT, "0"), (COMMIT, "-1"), (COMMIT, "1.5")]:
            with self.subTest(commit=commit, run_id=run_id):
                result = self.manifest(commit, run_id)
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse((self.root / "manifest.json").exists())

    def test_standalone_sql_gate_accepts_additive_and_rejects_destructive_sql(self):
        sql = self.root / "migrations.sql"
        result = self.invoke("check-sql", str(sql))
        self.assertEqual(result.returncode, 0, result.stderr)
        sql.write_text("ALTER TABLE example ALTER COLUMN id TYPE bigint;", encoding="utf-8")
        result = self.invoke("check-sql", str(sql))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("destructive SQL", result.stderr)

    def test_rejects_empty_missing_or_symlink_release_files(self):
        for name in ("images.tar.gz", "migrations.sql"):
            path = self.root / name
            original = path.read_bytes()
            for kind in ("empty", "missing", "symlink"):
                with self.subTest(name=name, kind=kind):
                    path.unlink()
                    if kind == "empty":
                        path.touch()
                    elif kind == "symlink":
                        target = self.root / "outside-file"
                        target.write_bytes(original)
                        path.symlink_to(target)
                    try:
                        result = self.manifest()
                        self.assertNotEqual(result.returncode, 0)
                        self.assertFalse((self.root / "manifest.json").exists())
                    finally:
                        if path.exists() or path.is_symlink():
                            path.unlink()
                        path.write_bytes(original)
                        (self.root / "manifest.json").unlink(missing_ok=True)

    def docker_fixture(self, tags=None, extras=None, transform=None):
        tags = tags or [f"mergen-api:{COMMIT}", f"mergen-web:{COMMIT}"]
        manifest = [
            {"Config": "api.json", "RepoTags": [tags[0]], "Layers": ["shared/layer.tar"], "LayerSources": {}},
            {"Config": "web.json", "RepoTags": [tags[1]], "Layers": ["shared/layer.tar"]},
        ]
        if transform:
            transform(manifest)
        members = {
            "index.json": b'{"schemaVersion":2,"manifests":[]}',
            "oci-layout": b'{"imageLayoutVersion":"1.0.0"}',
            "repositories": b'{}', "unreferenced/blob": b'untrusted unused metadata',
            "api.json": b'{"architecture":"amd64"}',
            "web.json": b'{"architecture":"amd64","os":"linux"}',
            "shared/layer.tar": b'unit-test layer bytes',
            "manifest.json": json.dumps(manifest).encode(),
        }
        source = self.root / "docker-save.tar"
        with tarfile.open(source, "w") as archive:
            for name, data in members.items():
                info = tarfile.TarInfo(name)
                info.size = len(data)
                archive.addfile(info, io.BytesIO(data))
            for info, data in extras or []:
                archive.addfile(info, io.BytesIO(data) if data is not None else None)
        return source, manifest, members

    def normalize(self, source):
        return self.invoke("normalize", "--input", str(source), "--output", str(self.root / "normalized.tar.gz"), "--commit", COMMIT)

    def test_hybrid_docker_archive_becomes_exact_docker_only_archive(self):
        source, manifest, members = self.docker_fixture()
        result = self.normalize(source)
        self.assertEqual(result.returncode, 0, result.stderr)
        with tarfile.open(self.root / "normalized.tar.gz", "r:gz") as archive:
            self.assertEqual(set(archive.getnames()), {"manifest.json", "api.json", "web.json", "shared/layer.tar"})
            self.assertEqual(len(archive.getmembers()), 4)
            self.assertTrue(all(member.isfile() for member in archive.getmembers()))
            for member in archive:
                self.assertEqual(archive.extractfile(member).read(), members[member.name])
            self.assertEqual(json.loads(archive.extractfile("manifest.json").read()), manifest)

    def test_normalize_requires_exactly_the_two_commit_image_tags(self):
        for tags in ([f"mergen-api:{COMMIT}", "mergen-web:latest"],
                     [f"mergen-api:{COMMIT}", f"mergen-api:{COMMIT}"],
                     [f"other-api:{COMMIT}", f"mergen-web:{COMMIT}"]):
            with self.subTest(tags=tags):
                source, _, _ = self.docker_fixture(tags=tags)
                result = self.normalize(source)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("image tags", result.stderr)

    def test_normalize_rejects_unsafe_members_even_when_unreferenced(self):
        cases = [("/absolute", tarfile.REGTYPE), ("../escape", tarfile.REGTYPE),
                 ("a/../escape", tarfile.REGTYPE), ("api.json", tarfile.REGTYPE),
                 ("unreferenced-link", tarfile.SYMTYPE), ("unreferenced-hardlink", tarfile.LNKTYPE)]
        for name, kind in cases:
            with self.subTest(name=name, kind=kind):
                info = tarfile.TarInfo(name)
                info.type = kind
                info.linkname = "api.json" if kind in (tarfile.SYMTYPE, tarfile.LNKTYPE) else ""
                source, _, _ = self.docker_fixture(extras=[(info, b"" if kind == tarfile.REGTYPE else None)])
                result = self.normalize(source)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("unsafe archive", result.stderr)

    def test_normalize_rejects_missing_malformed_or_metadata_payload_references(self):
        cases = [("Config", "missing.json"), ("Config", "index.json"),
                 ("Config", "manifest.json"), ("Layers", ["oci-layout"]),
                 ("Layers", ["repositories"]), ("Layers", "shared/layer.tar"),
                 ("Layers", ["../escape"])]
        for field, value in cases:
            with self.subTest(field=field, value=value):
                source, _, _ = self.docker_fixture(transform=lambda images: images[0].update({field: value}))
                result = self.normalize(source)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("payload reference", result.stderr)

    def test_manifest_has_exact_schema_and_real_file_hashes(self):
        result = self.manifest()
        self.assertEqual(result.returncode, 0, result.stderr)
        expected = {
            "schema_version": 1,
            "repository": "reyhantunc/mergen",
            "commit": COMMIT,
            "ci_run_id": 12345,
            "api_image": f"mergen-api:{COMMIT}",
            "web_image": f"mergen-web:{COMMIT}",
            "files": {name: hashlib.sha256((self.root / name).read_bytes()).hexdigest()
                      for name in ("images.tar.gz", "migrations.sql")},
        }
        self.assertEqual(json.loads((self.root / "manifest.json").read_text()), expected)


if __name__ == "__main__":
    unittest.main()
