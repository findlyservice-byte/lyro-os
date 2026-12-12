#!/usr/bin/env bash
# Start a locally built LYRO x86_64 AOSP image in the Android emulator.
#
# Usage:
#   AOSP_ROOT=/path/to/aosp bash tools/run-lyro-emulator.sh
#
# This script only runs an image that has already been built. It does not
# download Android sources or build the OS.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/aosp-source.env"

if [[ -z "${AOSP_ROOT:-}" ]]; then
    echo "ERROR: Set AOSP_ROOT to an existing AOSP checkout."
    exit 2
fi

AOSP_ROOT="$(cd -- "${AOSP_ROOT}" 2>/dev/null && pwd)" || {
    echo "ERROR: AOSP_ROOT does not exist."
    exit 2
}

if [[ ! -f "${AOSP_ROOT}/build/envsetup.sh" ]]; then
    echo "ERROR: AOSP_ROOT is not an AOSP checkout."
    exit 2
fi

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "${LYRO_AOSP_PRODUCT}-${LYRO_AOSP_VARIANT}"

RESOLVED_DEVICE="$(get_build_var TARGET_DEVICE)"
if [[ "${RESOLVED_DEVICE}" != "${LYRO_AOSP_DEVICE}" ]]; then
    echo "ERROR: Built LYRO product resolves to ${RESOLVED_DEVICE}, expected ${LYRO_AOSP_DEVICE}."
    exit 3
fi

PRODUCT_OUT="$(get_build_var PRODUCT_OUT)"
for image in system.img vendor.img userdata.img; do
    if [[ ! -f "${PRODUCT_OUT}/${image}" ]]; then
        echo "ERROR: Missing ${PRODUCT_OUT}/${image}"
        echo "Build LYRO first with tools/integrate-into-aosp.sh --build."
        exit 3
    fi
done

EMULATOR_BIN="$(command -v emulator || true)"
if [[ -z "${EMULATOR_BIN}" ]]; then
    echo "ERROR: Android emulator binary is not in PATH."
    echo "Use an AOSP checkout with the emulator package available."
    exit 4
fi

echo "Starting LYRO OS emulator image from: ${PRODUCT_OUT} (${RESOLVED_DEVICE})"
exec "${EMULATOR_BIN}" \
    -sysdir "${PRODUCT_OUT}" \
    -data "${PRODUCT_OUT}/userdata.img" \
    -no-snapshot \
    -wipe-data
