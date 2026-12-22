#!/usr/bin/env bash
# Installs only reviewed local scripts; never downloads executables from a release.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
[[ "${EUID}" -eq 0 ]] || { echo 'Run this installer as root on the existing Mergen k3s server.' >&2; exit 1; }
for command in kubectl k3s pg_restore python3 systemctl; do
  command -v "$command" >/dev/null || { echo "Missing requirement: $command" >&2; exit 1; }
done
[[ -r /etc/rancher/k3s/k3s.yaml ]] || { echo 'Existing k3s kubeconfig is required.' >&2; exit 1; }
[[ ! -e /etc/systemd/system/mergen-cd.service ]] || { echo 'Agent already installed; review and update explicitly instead of overwriting it.' >&2; exit 1; }
# A read-only backup + validation must succeed before installing infrastructure.
python3 "$ROOT/scripts/cd_agent.py" --backup-only --state-dir /var/lib/mergen-cd
install -d -m 0755 /usr/local/lib/mergen-cd
install -d -m 0700 /var/lib/mergen-cd/tmp
install -m 0644 "$ROOT/scripts/cd_agent.py" "$ROOT/scripts/cd_policy.py" "$ROOT/scripts/smoke_test.py" /usr/local/lib/mergen-cd/
install -m 0644 "$ROOT/deploy/mergen-cd.service" /etc/systemd/system/mergen-cd.service
install -m 0644 "$ROOT/deploy/mergen-cd.timer" /etc/systemd/system/mergen-cd.timer
systemd-analyze verify /etc/systemd/system/mergen-cd.service /etc/systemd/system/mergen-cd.timer
systemctl daemon-reload
systemctl enable --now mergen-cd.timer
systemctl start mergen-cd.service
systemctl is-enabled mergen-cd.timer
systemctl is-active mergen-cd.timer
