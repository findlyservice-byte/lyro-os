#!/usr/bin/env bash
# Sync pinned AOSP, integrate LYRO's ARM64 GSI and package a mobile system image.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/aosp-gsi-source.env"

AOSP_ROOT="${AOSP_ROOT:-${REPO_ROOT}/.aosp}"
AOSP_SYNC_JOBS="${AOSP_SYNC_JOBS:-4}"
AOSP_BUILD_JOBS="${AOSP_BUILD_JOBS:-8}"
LYRO_OUTPUT_DIR="${LYRO_OUTPUT_DIR:-${REPO_ROOT}/dist}"

[[ "${AOSP_SYNC_JOBS}" =~ ^[1-9][0-9]*$ && "${AOSP_BUILD_JOBS}" =~ ^[1-9][0-9]*$ ]] || {
    echo "ERROR: Sync/build job counts must be positive integers."; exit 2;
}
command -v repo >/dev/null 2>&1 || {
    echo "ERROR: Install Google's repo launcher on the dedicated Linux build host."
    exit 2
}

mkdir -p "${AOSP_ROOT}"
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"
cd "${AOSP_ROOT}"

if [[ -d "${AOSP_ROOT}/.repo" ]]; then
    bash "${REPO_ROOT}/tools/check-aosp-build-host.sh" "${AOSP_ROOT}" --after-sync
    [[ -f "${AOSP_ROOT}/.repo/manifest.xml" ]] || { echo "ERROR: Existing checkout has no resolved manifest."; exit 3; }
    CURRENT_BRANCH="$(python3 - "${AOSP_ROOT}/.repo/manifest.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
default = next((node for node in root if node.tag.rsplit("}", 1)[-1] == "default"), None)
print(default.attrib.get("revision", "") if default is not None else "")
PY
)"
    CURRENT_BRANCH="${CURRENT_BRANCH#refs/heads/}"
    [[ "${CURRENT_BRANCH}" == "${AOSP_MANIFEST_BRANCH}" ]] || {
        echo "ERROR: Existing checkout branch ${CURRENT_BRANCH:-unknown} does not match ${AOSP_MANIFEST_BRANCH}."
        exit 3
    }
else
    bash "${REPO_ROOT}/tools/check-aosp-build-host.sh" "${AOSP_ROOT}" --before-sync
    [[ -z "$(find "${AOSP_ROOT}" -mindepth 1 -maxdepth 1 -print -quit)" ]] || {
        echo "ERROR: AOSP_ROOT is not empty and has not been initialized with repo."; exit 3;
    }
    repo init -u "${AOSP_MANIFEST_URL}" -b "${AOSP_MANIFEST_BRANCH}" --partial-clone -c
fi

repo sync -c -j"${AOSP_SYNC_JOBS}"
cd "${REPO_ROOT}"
bash "${REPO_ROOT}/tools/check-aosp-build-host.sh" "${AOSP_ROOT}" --after-sync
AOSP_ROOT="${AOSP_ROOT}" AOSP_BUILD_JOBS="${AOSP_BUILD_JOBS}" \
    bash "${REPO_ROOT}/tools/integrate-lyro-gsi.sh" --build
AOSP_ROOT="${AOSP_ROOT}" \
    bash "${REPO_ROOT}/tools/package-lyro-gsi.sh" "${LYRO_OUTPUT_DIR}"

echo "LYRO mobile GSI package generated under ${LYRO_OUTPUT_DIR}"
