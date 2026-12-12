#!/usr/bin/env bash
# Sync LineageOS 14.1 sources, validate the exact Grand Prime variant,
# build the LYRO product and package the device-specific ROM ZIP.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/grand-prime.env"

AOSP_ROOT="${AOSP_ROOT:-${REPO_ROOT}/.lineage-grand-prime}"
SYNC_JOBS="${GP_SYNC_JOBS:-4}"
OUTPUT_DIR="${LYRO_OUTPUT_DIR:-${REPO_ROOT}/dist}"

[[ "${SYNC_JOBS}" =~ ^[1-9][0-9]*$ ]] || {
    echo "ERROR: GP_SYNC_JOBS must be a positive integer."
    exit 2
}

LYRO_SAMSUNG_MODEL="${LYRO_SAMSUNG_MODEL:-}" \
    bash "${REPO_ROOT}/tools/check-grand-prime-device.sh"

if [[ "$(uname -s)" != "Linux" || "$(uname -m)" != "x86_64" ]]; then
    echo "ERROR: The legacy LineageOS builder requires a Linux x86_64 host."
    exit 2
fi
command -v repo >/dev/null 2>&1 || {
    echo "ERROR: Google's repo launcher is required on the build host."
    exit 2
}
command -v java >/dev/null 2>&1 || {
    echo "ERROR: JDK 8 is required for the LineageOS 14.1 build."
    exit 2
}
JAVA_VERSION="$(java -version 2>&1 | head -n 1)"
if ! grep -Eq 'version "1\.8\.' <<< "${JAVA_VERSION}"; then
    echo "ERROR: This legacy source branch expects JDK 8; found: ${JAVA_VERSION}"
    exit 2
fi

mkdir -p "${AOSP_ROOT}"
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"
cd "${AOSP_ROOT}"

if [[ -d "${AOSP_ROOT}/.repo" ]]; then
    [[ -f "${AOSP_ROOT}/.repo/manifest.xml" ]] || {
        echo "ERROR: Existing .repo directory has no resolved manifest."
        exit 3
    }
    CURRENT_BRANCH="$(python3 - "${AOSP_ROOT}/.repo/manifest.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
default = next((node for node in root if node.tag.rsplit("}", 1)[-1] == "default"), None)
print(default.attrib.get("revision", "") if default is not None else "")
PY
)"
    CURRENT_BRANCH="${CURRENT_BRANCH#refs/heads/}"
    [[ "${CURRENT_BRANCH}" == "${GP_MANIFEST_BRANCH}" ]] || {
        echo "ERROR: Existing source uses ${CURRENT_BRANCH:-unknown}, expected ${GP_MANIFEST_BRANCH}."
        exit 3
    }
else
    [[ -z "$(find "${AOSP_ROOT}" -mindepth 1 -maxdepth 1 -print -quit)" ]] || {
        echo "ERROR: AOSP_ROOT is not empty and has not been initialized with repo."
        exit 3
    }
    repo init -u "${GP_MANIFEST_URL}" -b "${GP_MANIFEST_BRANCH}"
fi

mkdir -p "${AOSP_ROOT}/.repo/local_manifests"
cp "${REPO_ROOT}/build/legacy/local_manifests/lyro-grand-prime.xml" \
   "${AOSP_ROOT}/.repo/local_manifests/lyro-grand-prime.xml"

echo "Syncing LineageOS 14.1 and the pinned Grand Prime device/kernel projects..."
repo sync -c -j"${SYNC_JOBS}"

# Copy LYRO's Android 7-compatible product files into this independent source tree.
# The modern AOSP overlays/product must not be used by the legacy Android 7 build.
[[ -f "${REPO_ROOT}/vendor/lyro/AndroidProducts.mk" ]] || {
    echo "ERROR: LYRO product registration is missing from the repository."
    exit 5
}
[[ -f "${REPO_ROOT}/vendor/lyro/apps/LyroHome/Android.mk" ]] || {
    echo "ERROR: Legacy LyroHome Android.mk module is missing."
    exit 5
}
mkdir -p "${AOSP_ROOT}/vendor/lyro"
cp -a "${REPO_ROOT}/vendor/lyro/." "${AOSP_ROOT}/vendor/lyro/"

# The Grand Prime's 540x960 display uses a matching 270x480 boot animation.
python3 "${REPO_ROOT}/tools/create-bootanimation.py" \
    --output "${AOSP_ROOT}/vendor/lyro/bootanimation/bootanimation.zip" \
    --width 270 --height 480 --fps 24 --frames 24
python3 - "${AOSP_ROOT}/vendor/lyro/bootanimation/bootanimation.zip" <<'PY'
import sys
import zipfile
with zipfile.ZipFile(sys.argv[1]) as archive:
    description = archive.read("desc.txt").decode("ascii").splitlines()
    frames = [name for name in archive.namelist() if name.endswith(".png")]
if not description or description[0] != "270 480 24" or len(frames) != 24:
    raise SystemExit("Grand Prime boot animation has unexpected dimensions or frame count")
print("Grand Prime boot animation verified at 270x480, 24 fps.")
PY

test -s "${AOSP_ROOT}/vendor/lyro/products/lyro_gprimeltezt.mk"
test -s "${AOSP_ROOT}/vendor/lyro/lyro-grand-prime.mk"
test -s "${AOSP_ROOT}/vendor/lyro/bootanimation/bootanimation.zip"

echo "LYRO's legacy product layer is integrated into the LineageOS tree."

LYRO_SAMSUNG_MODEL="${LYRO_SAMSUNG_MODEL}" \
    bash "${REPO_ROOT}/tools/check-grand-prime-device.sh" \
    --source-tree "${AOSP_ROOT}" --require-vendor

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "${GP_PRODUCT}-userdebug"

RESOLVED_PRODUCT="$(get_build_var TARGET_PRODUCT)"
RESOLVED_DEVICE="$(get_build_var TARGET_DEVICE)"
RESOLVED_ARCH="$(get_build_var TARGET_ARCH)"
if [[ "${RESOLVED_PRODUCT}" != "${GP_PRODUCT}" ||
      "${RESOLVED_DEVICE}" != "${GP_DEVICE}" ||
      "${RESOLVED_ARCH}" != "${GP_ARCH}" ]]; then
    echo "ERROR: LineageOS selected an unexpected LYRO product."
    echo "Resolved: ${RESOLVED_PRODUCT} / ${RESOLVED_DEVICE} / ${RESOLVED_ARCH}"
    exit 7
fi

echo "Building LYRO for ${GP_MODEL} (${GP_DEVICE})..."
mka bacon

cd "${REPO_ROOT}"
AOSP_ROOT="${AOSP_ROOT}" LYRO_SAMSUNG_MODEL="${LYRO_SAMSUNG_MODEL}" \
    bash "${REPO_ROOT}/tools/package-lyro-grand-prime.sh" "${OUTPUT_DIR}"
