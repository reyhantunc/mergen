#!/usr/bin/env python3
"""Validate CI release inputs and produce the pull agent's integrity manifest."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import tarfile


def normalize_archive(source, output, commit):
    """Copy Docker manifest payloads only; never extract an archive to the host."""
    members = {}
    manifest = None
    with tarfile.open(source, "r|*") as archive:
        for member in archive:
            name = member.name.rstrip("/") if member.isdir() else member.name
            if (not name or "\\" in name or ":" in name
                    or any(part in ("", ".", "..") for part in name.split("/"))
                    or name in members or not (member.isfile() or member.isdir())):
                raise ValueError(f"unsafe archive member: {member.name!r}")
            members[name] = member.isfile()
            if name == "manifest.json":
                if not member.isfile() or member.size > 1024 * 1024:
                    raise ValueError("unsafe archive manifest")
                manifest_bytes = archive.extractfile(member).read()
                manifest = json.loads(manifest_bytes)
    expected_tags = {f"mergen-api:{commit}", f"mergen-web:{commit}"}
    if (not isinstance(manifest, list) or len(manifest) != 2
            or any(not isinstance(image, dict) or not isinstance(image.get("RepoTags"), list)
                   or len(image["RepoTags"]) != 1 or not isinstance(image["RepoTags"][0], str)
                   for image in manifest)
            or {image["RepoTags"][0] for image in manifest} != expected_tags):
        raise ValueError("Docker manifest must have exactly the two expected image tags")
    wanted = {"manifest.json"}
    forbidden = {"manifest.json", "index.json", "oci-layout", "repositories"}
    for image in manifest:
        if not isinstance(image.get("Config"), str) or not isinstance(image.get("Layers"), list):
            raise ValueError("invalid Docker payload reference types")
        references = [image["Config"], *image["Layers"]]
        if any(not isinstance(name, str) or name in forbidden or not members.get(name)
               for name in references):
            raise ValueError("missing or unsafe Docker payload reference")
        wanted.update(references)
    with tarfile.open(str(source), "r|*") as incoming, tarfile.open(str(output), "w|gz") as outgoing:
        for member in incoming:
            if member.name in wanted:
                clean = tarfile.TarInfo(member.name)
                clean.size = member.size
                clean.mode = 0o644
                outgoing.addfile(clean, incoming.extractfile(member))


def check_sql(path):
    """Fail closed on destructive keywords, even in strings or comments.

    This is a conservative release gate, not a general-purpose SQL parser.
    Removing comments also catches keywords separated by SQL comments.
    """
    sql = path.read_text(encoding="utf-8")
    without_comments = re.sub(r"/\*.*?\*/|--[^\n]*", " ", sql, flags=re.DOTALL)
    pattern = r"\b(?:DROP|TRUNCATE)\b|\bDELETE\s+FROM\b|\bALTER\s+COLUMN\b"
    if any(re.search(pattern, text, re.IGNORECASE) for text in (sql, without_comments)):
        raise ValueError("destructive SQL requires a separately reviewed manual migration")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    manifest = commands.add_parser("manifest")
    manifest.add_argument("--directory", type=Path, required=True)
    manifest.add_argument("--commit", required=True)
    manifest.add_argument("--run-id", type=int, required=True)
    normalize = commands.add_parser("normalize")
    normalize.add_argument("--input", type=Path, required=True)
    normalize.add_argument("--output", type=Path, required=True)
    normalize.add_argument("--commit", required=True)
    sql = commands.add_parser("check-sql")
    sql.add_argument("path", type=Path)
    args = parser.parse_args()
    if args.command == "check-sql":
        check_sql(args.path)
        return
    if not re.fullmatch(r"[0-9a-f]{40}", args.commit):
        parser.error("commit must be a full 40-character lowercase hexadecimal SHA")
    if args.command == "normalize":
        normalize_archive(args.input, args.output, args.commit)
        return
    if args.run_id <= 0:
        parser.error("run ID must be a positive integer")
    files = {}
    for name in ("images.tar.gz", "migrations.sql"):
        path = args.directory / name
        if path.is_symlink() or not path.is_file() or path.stat().st_size == 0:
            parser.error(f"release file must be a nonempty regular file: {name}")
        with path.open("rb") as stream:
            files[name] = hashlib.file_digest(stream, "sha256").hexdigest()
    check_sql(args.directory / "migrations.sql")
    data = {
        "schema_version": 1,
        "repository": "reyhantunc/mergen",
        "commit": args.commit,
        "ci_run_id": args.run_id,
        "api_image": f"mergen-api:{args.commit}",
        "web_image": f"mergen-web:{args.commit}",
        "files": files,
    }
    (args.directory / "manifest.json").write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
