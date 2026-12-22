#!/usr/bin/env python3
"""Root-owned, pull-only Mergen release consumer; never a GitHub Actions runner."""
import argparse
import datetime
import fcntl
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import time
import urllib.request

from cd_policy import REPOSITORY, deployment_patches, validate_approval, validate_manifest, verify_bundle

API = "https://api.github.com/repos/" + REPOSITORY


def request_json(url):
    request = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "Mergen-CD/1"})
    with urllib.request.urlopen(request, timeout=30) as response:
        body = response.read(2 * 1024 * 1024 + 1)
    if len(body) > 2 * 1024 * 1024:
        raise ValueError("Oversized metadata response")
    return json.loads(body)


def save_json(path, data):
    temporary = path.with_suffix(".tmp")
    with temporary.open("w", encoding="utf-8") as stream:
        json.dump(data, stream, indent=2)
        stream.flush()
        os.fsync(stream.fileno())
    temporary.replace(path)


def download_asset(tag, name, path):
    # Construct a fixed repository URL; never execute paths or URLs from a manifest.
    url = "https://github.com/" + REPOSITORY + "/releases/download/" + tag + "/" + name
    temporary = path.with_suffix(".download")
    request = urllib.request.Request(url, headers={"User-Agent": "Mergen-CD/1"})
    size = 0
    try:
        with urllib.request.urlopen(request, timeout=120) as response, temporary.open("wb") as output:
            while block := response.read(1024 * 1024):
                size += len(block)
                if size > 512 * 1024 * 1024:
                    raise ValueError("Deployment asset exceeds limit")
                output.write(block)
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def kube(*args, **kwargs):
    return subprocess.run(["kubectl", "--namespace=mergen", *args], check=True,
                          timeout=300, **kwargs)


def snapshot():
    return {name: json.loads(kube("get", "deployment", name, "-o", "json", capture_output=True).stdout)
            for name in ("mergen-api", "mergen-web")}


def backup_database(directory):
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    dump = directory / "orkhon.dump"
    with dump.open("xb") as output:
        kube("exec", "deployment/postgres", "--", "sh", "-c",
             'exec pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc', stdout=output)
    subprocess.run(["pg_restore", "--list", str(dump)], check=True, stdout=subprocess.DEVNULL, timeout=60)
    subprocess.run(["pg_restore", "--file=/dev/null", str(dump)], check=True, timeout=60)
    save_json(directory / "deployments.json", snapshot())
    return dump


def smoke(base_url):
    script = Path(__file__).with_name("smoke_test.py")
    for attempt in range(3):
        result = subprocess.run([sys.executable, str(script), base_url], timeout=120)
        if result.returncode == 0:
            return
        if attempt < 2:
            time.sleep(5)
    raise RuntimeError("Live HTTP/database smoke check failed")


def select_release(state):
    releases = request_json(API + "/releases?per_page=20")
    candidates = [r for r in releases if re.fullmatch(r"mergen-deploy-[1-9][0-9]*", r.get("tag_name", ""))
                  and not r.get("draft") and not r.get("prerelease")]
    if not candidates:
        return None
    release = max(candidates, key=lambda r: r["id"])
    if type(release.get("id")) is not int or release["id"] <= state.get("last_attempt_release_id", 0):
        return None
    return release


def inspect_release(release):
    deploy_run_id = int(release["tag_name"].removeprefix("mergen-deploy-"))
    deploy_run = request_json(API + "/actions/runs/" + str(deploy_run_id))
    if deploy_run.get("status") != "completed":
        return None
    names = [a.get("name") for a in release.get("assets", [])]
    if len(names) != 3 or set(names) != {"manifest.json", "images.tar.gz", "migrations.sql"}:
        raise ValueError("Expected exactly three deployment release assets")
    manifest_url = "https://github.com/" + REPOSITORY + "/releases/download/" + release["tag_name"] + "/manifest.json"
    data = validate_manifest(request_json(manifest_url))
    ci_run = request_json(API + "/actions/runs/" + str(data["ci_run_id"]))
    reviews = request_json(API + "/actions/runs/" + str(deploy_run_id) + "/approvals")
    main = request_json(API + "/git/ref/heads/main")["object"]["sha"]
    validate_approval(release, deploy_run, ci_run, reviews, data, main)
    return data


def import_images(path, executor=subprocess.run):
    import gzip
    temporary = path.with_name("images-import.tar")
    if temporary.is_symlink():
        raise ValueError("Unexpected image import path")
    try:
        size = 0
        with gzip.open(path, "rb") as incoming, temporary.open("wb") as output:
            while block := incoming.read(1024 * 1024):
                size += len(block)
                if size > 2 * 1024 ** 3:
                    raise ValueError("Expanded image archive exceeds limit")
                output.write(block)
        executor(["k3s", "ctr", "--namespace", "k8s.io", "images", "import", "--local", "--platform", "linux/amd64",
                  str(temporary)], check=True, timeout=300)
    finally:
        temporary.unlink(missing_ok=True)


def run_attempt(state_file, state, release, data, operation):
    state.pop("error", None)
    state.update(last_attempt_release_id=release["id"], status="preparing", commit=data["commit"],
                 deploy_run_id=int(release["tag_name"].split("-")[-1]))
    save_json(state_file, state)
    try:
        operation()
        state.update(status="deployed", last_deployed_commit=data["commit"])
    except Exception as error:
        state.update(status="failed", error=str(error))
        save_json(state_file, state)
        raise
    save_json(state_file, state)


def consume(state_dir, apply, base_url):
    state_file = state_dir / "state.json"
    state = json.loads(state_file.read_text()) if state_file.exists() else {}
    release = select_release(state)
    if release is None:
        print(json.dumps({"status": "idle", "detail": "No new approved release", "previous": state.get("status")}))
        return
    data = inspect_release(release)
    if data is None:
        print(json.dumps({"status": "waiting", "release": release["tag_name"]}))
        return
    print(json.dumps({"status": "approved", "release": release["tag_name"], "commit": data["commit"], "apply": apply}), flush=True)
    if not apply:
        return
    def perform():
        directory = state_dir / "releases" / str(release["id"])
        directory.mkdir(mode=0o700, parents=True, exist_ok=True)
        save_json(directory / "manifest.json", data)
        for name in ("images.tar.gz", "migrations.sql"):
            download_asset(release["tag_name"], name, directory / name)
        verify_bundle(directory, data)
        snapshots = snapshot()
        patches = deployment_patches(snapshots["mergen-api"], snapshots["mergen-web"], data)
        backup_dir = state_dir / "backups" / (datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ") + "-" + str(release["id"]))
        dump = backup_database(backup_dir)
        save_json(backup_dir / "patches.json", patches)
        state["backup"] = str(dump)
        save_json(state_file, state)
        import_images(directory / "images.tar.gz")
        state["status"] = "applying"
        save_json(state_file, state)
        def verify_images():
            current = snapshot()
            readback = deployment_patches(current["mergen-api"], current["mergen-web"], data)
            if any(p["forward"] != p["rollback"] for p in readback.values()):
                raise RuntimeError("Deployment image readback does not match approved commit")
        rollout(patches, kube, lambda: smoke(base_url), verify=verify_images)
    run_attempt(state_file, state, release, data, perform)
    print(json.dumps(state), flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Check release approval metadata without changing deployments")
    mode.add_argument("--apply", action="store_true", help="Apply a newly approved release; requires local root administration")
    mode.add_argument("--verify-bundle", type=Path, help="Verify an existing bundle without network or Kubernetes")
    mode.add_argument("--backup-only", action="store_true", help="Create and validate a protected local backup only")
    parser.add_argument("--state-dir", type=Path, default=Path("/var/lib/mergen-cd"))
    parser.add_argument("--base-url", default="http://127.0.0.1:30880")
    args = parser.parse_args()
    if args.verify_bundle:
        data = json.loads((args.verify_bundle / "manifest.json").read_text())
        verify_bundle(args.verify_bundle, data)
        print("Bundle checksums, image names and additive migration policy verified")
        return
    os.umask(0o077)
    args.state_dir.mkdir(mode=0o700, parents=True, exist_ok=True)
    with (args.state_dir / "agent.lock").open("w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if args.backup_only:
            directory = args.state_dir / "backups" / datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ-manual")
            print("Validated backup:", backup_database(directory))
        else:
            consume(args.state_dir, args.apply, args.base_url)


def rollout(patches, kube, probe, verify=None):
    touched = []
    try:
        for name in ("mergen-api", "mergen-web"):
            touched.append(name)
            kube("patch", "deployment", name, "--type=strategic", "-p", json.dumps(patches[name]["forward"]))
            kube("rollout", "status", "deployment/" + name, "--timeout=240s")
        probe()
        if verify is not None:
            verify()
    except Exception as original:
        errors = []
        for name in reversed(touched):
            try:
                kube("patch", "deployment", name, "--type=strategic", "-p", json.dumps(patches[name]["rollback"]))
                kube("rollout", "status", "deployment/" + name, "--timeout=240s")
            except Exception as rollback_error:
                errors.append(str(rollback_error))
        try:
            probe()
        except Exception as probe_error:
            errors.append(str(probe_error))
        if errors:
            raise RuntimeError("Deployment failed; rollback also needs operator attention: " + "; ".join(errors)) from original
        raise RuntimeError("Deployment failed; previous images restored and health checked") from original


if __name__ == "__main__":
    def terminate(signum, frame):
        raise RuntimeError("Deployment agent interrupted; check state and rollback log")
    signal.signal(signal.SIGTERM, terminate)
    main()
