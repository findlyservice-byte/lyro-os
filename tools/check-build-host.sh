#!/usr/bin/env bash
set -eu

printf '\n=== LYRO OS build-host check ===\n'
printf '\n-- Operating system --\n'
uname -a
if [ -r /etc/os-release ]; then
  . /etc/os-release
  printf 'OS: %s\n' "${PRETTY_NAME:-unknown}"
fi

printf '\n-- CPU --\n'
printf 'Architecture: '; uname -m
printf 'Logical CPUs: '; getconf _NPROCESSORS_ONLN 2>/dev/null || echo unknown

printf '\n-- Memory --\n'
if command -v free >/dev/null 2>&1; then free -h; else echo 'free command unavailable'; fi

printf '\n-- Disk space --\n'
df -h .

printf '\n-- Required tools --\n'
for tool in git curl python3 make gcc g++; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%-10s %s\n' "$tool" "$(command -v "$tool")"
  else
    printf '%-10s MISSING\n' "$tool"
  fi
done

printf '\n-- AOSP repo launcher --\n'
if command -v repo >/dev/null 2>&1; then
  repo version || true
else
  echo 'repo launcher not installed (expected at this stage)'
fi

printf '\n=== End of check. Share this output before starting an AOSP sync. ===\n'
