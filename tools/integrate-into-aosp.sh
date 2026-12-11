#!/usr/bin/env bash
# Integrate the LYRO product layer into an existing AOSP checkout.
#
# Usage:
#   AOSP_ROOT=/path/to/aosp bash tools/integrate-into-aosp.sh
#   AOSP_ROOT=/path/to/aosp bash tools/integrate-into-aosp.sh --build
#
# This script does not download AOSP or install host packages.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
LYRO_VENDOR_DIR="${REPO_ROOT}/vendor/lyro"

if [[ -z "${AOSP_ROOT:-}" ]]; then
    echo "ERROR: AOSP_ROOT is not set."
    echo "Set it to the root of an existing AOSP source checkout."
    exit 2
fi

AOSP_ROOT="$(cd -- "${AOSP_ROOT}" 2>/dev/null && pwd)" || {
    echo "ERROR: AOSP_ROOT does not exist: ${AOSP_ROOT}"
    exit 2
}

if [[ ! -f "${AOSP_ROOT}/build/envsetup.sh" ]]; then
    echo "ERROR: ${AOSP_ROOT} is not an AOSP source tree (build/envsetup.sh missing)."
    exit 2
fi

if [[ ! -f "${LYRO_VENDOR_DIR}/AndroidProducts.mk" ]]; then
    echo "ERROR: LYRO product files are missing from ${LYRO_VENDOR_DIR}."
    exit 2
fi

mkdir -p "${AOSP_ROOT}/vendor/lyro"
cp -a "${LYRO_VENDOR_DIR}/." "${AOSP_ROOT}/vendor/lyro/"

echo "LYRO product layer copied into: ${AOSP_ROOT}/vendor/lyro"
echo "Loading AOSP build environment..."

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh

echo "Selecting LYRO target..."
lunch lyro_x86_64-userdebug

if [[ "${1:-}" == "--build" ]]; then
    echo "Starting LYRO build..."
    m
else
    echo
    echo "Integration complete. No build was started."
    echo "When the build host is ready, run this script again with --build."
fi
