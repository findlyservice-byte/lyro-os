#!/usr/bin/env bash
# Fetch the complete pinned AOSP source, integrate LYRO, build and package it.
#
# This script is intended for a dedicated Linux x86_64 build host. It checks
# the published AOSP resource requirements before downloading hundreds of
# repositories. It does not install host packages or use paid build services.
#
# Environment:
#   AOSP_ROOT          checkout directory (default: .aosp next to this repo)
#   AOSP_SYNC_JOBS     repo sync parallelism (default: 4)
#   AOSP_BUILD_JOBS    Soong/Ninja parallelism (default: 8)
#   LYRO_OUTPUT_DIR    package destination (default: ./dist)

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/aosp-source.env"

AOSP_ROOT="${AOSP_ROOT:-${REPO_ROOT}/.aosp}"
AOSP_SYNC_JOBS="${AOSP_SYNC_JOBS:-4}"
AOSP_BUILD_JOBS="${AOSP_BUILD_JOBS:-8}"
LYRO_OUTPUT_DIR="${LYRO_OUTPUT_DIR:-${REPO_ROOT}/dist}"

if [[ ! "${AOSP_SYNC_JOBS}" =~ ^[1-9][0-9]*$ || ! "${AOSP_BUILD_JOBS}" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERROR: AOSP_SYNC_JOBS and AOSP_BUILD_JOBS must be positive integers."
    exit 2
fi

if ! command -v repo >/dev/null 2>&1; then
    echo "ERROR: The Android 'repo' launcher is not installed on this build host."
    echo "Install the official AOSP repo tool following:"
    echo "https://source.android.com/docs/setup/download"
    exit 2
fi

mkdir -p "${AOSP_ROOT}"
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"
cd "${AOSP_ROOT}"

if [[ -d "${AOSP_ROOT}/.repo" ]]; then
    # Reusing a previously synced checkout only needs room for generated output.
    bash "${REPO_ROOT}/tools/check-aosp-build-host.sh" "${AOSP_ROOT}" --after-sync
    echo "Found an existing repo checkout; checking its manifest branch."
    if [[ ! -f "${AOSP_ROOT}/.repo/manifest.xml" ]]; then
        echo "ERROR: Existing .repo directory has no resolved manifest.xml."
        exit 3
    fi
    CURRENT_BRANCH="$(python3 - "${AOSP_ROOT}/.repo/manifest.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
default = next(
    (node for node in root if node.tag.rsplit("}", 1)[-1] == "default"),
    None,
)
print(default.attrib.get("revision", "") if default is not None else "")
PY
    )"
    CURRENT_BRANCH="${CURRENT_BRANCH#refs/heads/}"
    if [[ "${CURRENT_BRANCH}" != "${AOSP_MANIFEST_BRANCH}" ]]; then
        echo "ERROR: Existing checkout uses ${CURRENT_BRANCH:-an unknown branch}."
        echo "LYRO is pinned to ${AOSP_MANIFEST_BRANCH}; refusing to replace the checkout."
        exit 3
    fi
else
    # The first full checkout needs the larger source + output disk budget.
    bash "${REPO_ROOT}/tools/check-aosp-build-host.sh" "${AOSP_ROOT}" --before-sync
    if [[ -n "$(find "${AOSP_ROOT}" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
        echo "ERROR: ${AOSP_ROOT} is not empty and is not an initialized repo checkout."
        echo "Choose a new AOSP_ROOT or empty that directory yourself."
        exit 3
    fi
    echo "Initializing ${AOSP_PLATFORM_RELEASE} from ${AOSP_MANIFEST_BRANCH}..."
    repo init -u "${AOSP_MANIFEST_URL}" -b "${AOSP_MANIFEST_BRANCH}" --partial-clone -c
fi

echo "Syncing complete AOSP source (jobs: ${AOSP_SYNC_JOBS})..."
repo sync -c -j"${AOSP_SYNC_JOBS}"

cd "${REPO_ROOT}"
bash "${REPO_ROOT}/tools/check-aosp-build-host.sh" "${AOSP_ROOT}" --after-sync

echo "Integrating LYRO and compiling ${LYRO_AOSP_PRODUCT}-${LYRO_AOSP_VARIANT}..."
AOSP_ROOT="${AOSP_ROOT}" AOSP_BUILD_JOBS="${AOSP_BUILD_JOBS}" \
    bash "${REPO_ROOT}/tools/integrate-into-aosp.sh" --build

echo "Packaging emulator system images..."
AOSP_ROOT="${AOSP_ROOT}" \
    bash "${REPO_ROOT}/tools/package-lyro-image.sh" "${LYRO_OUTPUT_DIR}"

echo
echo "LYRO AOSP image build finished."
echo "Downloadable package(s): ${LYRO_OUTPUT_DIR}"
