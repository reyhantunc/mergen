"""Fail-closed validation for the fixed Mergen deployment protocol."""
import re

REPOSITORY = "reyhantunc/mergen"
REVIEWER_ID = 108273828


def validate_manifest(data):
    if not isinstance(data, dict) or type(data.get("schema_version")) is not int or data["schema_version"] != 1:
        raise ValueError("Unsupported manifest schema")
    sha = data.get("commit", "")
    if not isinstance(sha, str) or not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise ValueError("Invalid commit")
    if data.get("repository") != REPOSITORY:
        raise ValueError("Wrong repository")
    if type(data.get("ci_run_id")) is not int or data["ci_run_id"] <= 0:
        raise ValueError("Invalid CI run")
    if data.get("api_image") != "mergen-api:" + sha or data.get("web_image") != "mergen-web:" + sha:
        raise ValueError("Images must be commit-bound")
    files = data.get("files", {})
    if not isinstance(files, dict) or set(files) != {"images.tar.gz", "migrations.sql"}:
        raise ValueError("Unexpected files")
    if any(not isinstance(v, str) or not re.fullmatch(r"[0-9a-f]{64}", v) for v in files.values()):
        raise ValueError("Invalid file checksum")
    return data


def validate_approval(release, deploy_run, ci_run, reviews, data, main_sha):
    data = validate_manifest(data)
    sha = data["commit"]
    if main_sha != sha:
        raise ValueError("Release is no longer current main")
    for run, path, events in ((ci_run, ".github/workflows/ci.yml", {"push", "workflow_dispatch"}),
                              (deploy_run, ".github/workflows/deploy.yml", {"workflow_dispatch"})):
        if (run.get("head_sha") != sha or run.get("head_branch") != "main"
                or run.get("head_repository", {}).get("full_name") != REPOSITORY
                or run.get("path") != path or run.get("event") not in events
                or run.get("status") != "completed" or run.get("conclusion") != "success"):
            raise ValueError("Untrusted or unsuccessful workflow")
    if ci_run.get("id") != data["ci_run_id"]:
        raise ValueError("CI run does not match manifest")
    if deploy_run.get("run_attempt") != 1:
        raise ValueError("Start a new deployment instead of rerunning an approved run")
    if (release.get("tag_name") != "mergen-deploy-" + str(deploy_run.get("id"))
            or release.get("target_commitish") != sha
            or release.get("draft") is not False or release.get("prerelease") is not False
            or release.get("author", {}).get("login") != "github-actions[bot]"):
        raise ValueError("Release provenance mismatch")
    matching = [r for r in reviews if any(e.get("name") == "production" for e in r.get("environments", []))]
    if any(r.get("state") == "rejected" for r in matching):
        raise ValueError("Deployment was rejected")
    if not any(r.get("state") == "approved" and r.get("user", {}).get("id") == REVIEWER_ID for r in matching):
        raise ValueError("Owner's explicit production approval is missing")
    return sha


def deployment_patches(api, web, data):
    validate_manifest(data)
    result = {}
    for deployment, name, container, image in (
            (api, "mergen-api", "api", data["api_image"]),
            (web, "mergen-web", "web", data["web_image"])):
        if deployment.get("metadata", {}).get("namespace") != "mergen" or deployment["metadata"].get("name") != name:
            raise ValueError("Only the fixed mergen deployments may be changed")
        pod = deployment["spec"]["template"]["spec"]
        old = [c for c in pod["containers"] if c["name"] == container]
        if len(old) != 1:
            raise ValueError("Unexpected deployment container names")
        new_spec = {"containers": [{"name": container, "image": image}]}
        old_spec = {"containers": [{"name": container, "image": old[0]["image"]}]}
        if name == "mergen-api":
            migration = [c for c in pod.get("initContainers", []) if c["name"] == "migrate"]
            if len(migration) != 1:
                raise ValueError("A single migrate init container is required")
            new_spec["initContainers"] = [{"name": "migrate", "image": image}]
            old_spec["initContainers"] = [{"name": "migrate", "image": migration[0]["image"]}]
        result[name] = {"forward": {"spec": {"template": {"spec": new_spec}}},
                        "rollback": {"spec": {"template": {"spec": old_spec}}}}
    return result


def verify_bundle(root, data):
    import hashlib
    import json
    import tarfile
    from pathlib import Path
    validate_manifest(data)
    root = Path(root)
    for name, expected in data["files"].items():
        path = root / name
        if path.is_symlink() or not path.is_file() or not 0 < path.stat().st_size <= 512 * 1024 * 1024:
            raise ValueError("Invalid bundle member")
        with path.open("rb") as stream:
            actual = hashlib.file_digest(stream, "sha256").hexdigest()
        if actual != expected:
            raise ValueError("Bundle checksum mismatch: " + name)
    sql = (root / "migrations.sql").read_text(encoding="utf-8-sig")
    sql = re.sub(r"/\*.*?\*/|--[^\n]*", " ", sql, flags=re.S)
    if re.search(r"\b(?:DROP|TRUNCATE)\b|\bDELETE\s+FROM\b|\bALTER\s+COLUMN\b", sql, flags=re.I):
        raise ValueError("Potentially destructive migrations need a separate manual procedure")
    with tarfile.open(root / "images.tar.gz", "r:gz") as archive:
        from pathlib import PurePosixPath
        members = {}
        expanded_size = 0
        for member in archive:
            path = PurePosixPath(member.name)
            if (not member.isfile() or path.is_absolute() or ".." in path.parts
                    or "\\" in member.name or path.as_posix() != member.name
                    or member.name in members):
                raise ValueError("Ambiguous or unsafe archive member")
            if member.name in {"index.json", "oci-layout", "repositories"}:
                raise ValueError("Only normalized Docker-only archives are accepted")
            expanded_size += member.size
            if expanded_size > 2 * 1024 ** 3 or len(members) >= 4096:
                raise ValueError("Archive expansion exceeds limits")
            members[member.name] = member
        member = members.get("manifest.json")
        if member is None or member.size > 1024 * 1024:
            raise ValueError("Invalid Docker image manifest")
        image_manifest = json.load(archive.extractfile(member))
        if not isinstance(image_manifest, list) or len(image_manifest) != 2:
            raise ValueError("Exactly two Docker image entries are required")
        referenced = {"manifest.json"}
        tags = []
        for image in image_manifest:
            if not isinstance(image, dict) or len(image.get("RepoTags", [])) != 1:
                raise ValueError("Exactly one approved tag per image is required")
            tags.append(image["RepoTags"][0].removeprefix("docker.io/library/"))
            config = image.get("Config")
            layers = image.get("Layers")
            if (not isinstance(config, str) or not isinstance(layers, list) or not layers
                    or any(not isinstance(layer, str) for layer in layers)):
                raise ValueError("Invalid Docker file references")
            referenced.update([config, *layers])
            if config not in members or members[config].size > 2 * 1024 * 1024:
                raise ValueError("Missing or oversized image config")
            config_data = json.load(archive.extractfile(members[config]))
            if config_data.get("os") != "linux" or config_data.get("architecture") != "amd64":
                raise ValueError("Only linux/amd64 images are supported by this server")
        if set(members) != referenced:
            raise ValueError("Archive contains missing or unreferenced files")
    if set(tags) != {data["api_image"], data["web_image"]}:
        raise ValueError("Archive contains unexpected image names")
