#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "Run this as your user, without sudo." >&2
  exit 1
fi

for cmd in systemctl fprintd-list fprintd-enroll; do
  command -v "$cmd" >/dev/null || {
    echo "Missing required command: $cmd" >&2
    exit 1
  }
done

systemctl is-active --quiet fprintd || {
  echo "fprintd.service is not active." >&2
  exit 1
}

for service in sudo polkit-1; do
  grep -q pam_fprintd "/etc/pam.d/$service" || {
    echo "pam_fprintd is not enabled for PAM service '$service'." >&2
    exit 1
  }
done

user=$(id -un)
fingerprints=$(fprintd-list "$user")

if grep -q '^found 0 devices' <<<"$fingerprints"; then
  echo "No fingerprint reader found." >&2
  exit 1
fi

if grep -q 'has no fingers enrolled' <<<"$fingerprints"; then
  fprintd-enroll -f right-index-finger "$user"
else
  printf '%s\n' "$fingerprints"
fi
