#!/usr/bin/env bash
# Check the host before syncing/building a complete AOSP checkout.
#
# Usage:
#   tools/check-aosp-build-host.sh /path/to/workspace --before-sync
#   tools/check-aosp-build-host.sh /path/to/aosp --after-sync
#
# AOSP's published 400 GiB planning figure covers checkout + build space.
# Once the source tree is already synced, keep at least 150 GiB free for output.

set -Eeuo pipefail

WORK_DIR="${1:-$PWD}"
MODE="${2:---before-sync}"

case "${MODE}" in
    --before-sync)
        REQUIRED_DISK_KB=$((400 * 1024 * 1024))
        DISK_LABEL="400 GiB free before source sync"
        ;;
    --after-sync)
        REQUIRED_DISK_KB=$((150 * 1024 * 1024))
        DISK_LABEL="150 GiB free after source sync"
        ;;
    *)
        echo "Usage: $0 [workspace] [--before-sync|--after-sync]"
        exit 2
        ;;
esac

if [[ "$(uname -s)" != "Linux" || "$(uname -m)" != "x86_64" ]]; then
    echo "ERROR: LYRO's AOSP build target requires Linux x86_64."
    echo "Detected: $(uname -s) / $(uname -m)"
    exit 3
fi

mkdir -p "${WORK_DIR}"
WORK_DIR="$(cd -- "${WORK_DIR}" && pwd)"

TOTAL_MEMORY_KB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
FREE_DISK_KB="$(df -Pk "${WORK_DIR}" | awk 'NR == 2 {print $4}')"
CPU_COUNT="$(nproc)"

echo "LYRO AOSP build-host preflight"
echo "  Workspace:       ${WORK_DIR}"
echo "  Architecture:    $(uname -m)"
echo "  CPU threads:     ${CPU_COUNT}"
echo "  Memory:          $(("${TOTAL_MEMORY_KB:-0}" / 1024 / 1024)) GiB"
echo "  Free disk:       $(("${FREE_DISK_KB:-0}" / 1024 / 1024)) GiB"
echo "  Required disk:   ${DISK_LABEL}"

if [[ "${TOTAL_MEMORY_KB:-0}" -lt $((64 * 1024 * 1024)) ]]; then
    echo "ERROR: AOSP's documented minimum is 64 GiB RAM."
    exit 4
fi
if [[ "${FREE_DISK_KB:-0}" -lt "${REQUIRED_DISK_KB}" ]]; then
    echo "ERROR: Insufficient free disk space: ${DISK_LABEL}."
    exit 4
fi
if [[ "${CPU_COUNT}" -lt 8 ]]; then
    echo "WARNING: Fewer than 8 CPU threads detected; a full build may be very slow."
fi

echo "PASS: host meets the configured LYRO AOSP preflight."
