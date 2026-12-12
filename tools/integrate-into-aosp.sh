#!/usr/bin/env bash
# Integrate the LYRO product layer into an existing AOSP checkout.
#
# Usage:
#   AOSP_ROOT=/path/to/aosp bash tools/integrate-into-aosp.sh
#   AOSP_ROOT=/path/to/aosp bash tools/integrate-into-aosp.sh --check
#   AOSP_ROOT=/path/to/aosp bash tools/integrate-into-aosp.sh --build
#
# --check validates the product and Soong module graph with "m nothing".
# --build starts a complete AOSP build and should only be used on a
# workstation meeting the official AOSP hardware requirements.
# This script does not download AOSP or install host packages.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
LYRO_VENDOR_DIR="${REPO_ROOT}/vendor/lyro"
AOSP_SOURCE_CONFIG="${REPO_ROOT}/build/aosp-source.env"
MODE="${1:-}"

if [[ ! -f "${AOSP_SOURCE_CONFIG}" ]]; then
    echo "ERROR: Pinned AOSP source configuration is missing: ${AOSP_SOURCE_CONFIG}"
    exit 2
fi
# shellcheck disable=SC1091
source "${AOSP_SOURCE_CONFIG}"

case "${MODE}" in
    ""|--check|--build) ;;
    *)
        echo "Usage: AOSP_ROOT=/path/to/aosp $0 [--check|--build]"
        exit 2
        ;;
esac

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

# Refuse to integrate against an arbitrary or floating platform checkout. The
# overlays and product have to be validated against the exact release branch.
AOSP_MANIFEST_FILE="${AOSP_ROOT}/.repo/manifest.xml"
if [[ ! -f "${AOSP_MANIFEST_FILE}" ]]; then
    echo "ERROR: AOSP manifest metadata is missing: ${AOSP_MANIFEST_FILE}"
    echo "Initialize the checkout with the pinned branch: ${AOSP_MANIFEST_BRANCH}"
    exit 2
fi

ACTUAL_MANIFEST_BRANCH="$(python3 - "${AOSP_MANIFEST_FILE}" <<'PY'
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
ACTUAL_MANIFEST_BRANCH="${ACTUAL_MANIFEST_BRANCH#refs/heads/}"
if [[ "${ACTUAL_MANIFEST_BRANCH}" != "${AOSP_MANIFEST_BRANCH}" ]]; then
    echo "ERROR: This LYRO revision is pinned to ${AOSP_PLATFORM_RELEASE}."
    echo "Expected manifest branch: ${AOSP_MANIFEST_BRANCH}"
    echo "Actual manifest branch:   ${ACTUAL_MANIFEST_BRANCH:-missing}"
    exit 2
fi
echo "Verified AOSP source: ${AOSP_PLATFORM_RELEASE} (API ${AOSP_API_LEVEL})"

if [[ ! -f "${AOSP_ROOT}/build/target/product/sdk_phone_x86_64.mk" ]]; then
    echo "ERROR: This AOSP checkout has no sdk_phone_x86_64 emulator product."
    echo "LYRO's first target requires the AOSP x86_64 phone emulator product."
    exit 2
fi

if [[ ! -f "${LYRO_VENDOR_DIR}/AndroidProducts.mk" ]]; then
    echo "ERROR: LYRO product files are missing from ${LYRO_VENDOR_DIR}."
    exit 2
fi

AOSP_DEVICE_DEFAULT_COLORS="${AOSP_ROOT}/frameworks/base/core/res/res/values/colors_device_defaults.xml"
LYRO_DEVICE_DEFAULT_COLORS="${LYRO_VENDOR_DIR}/overlay/frameworks/base/core/res/res/values/colors_device_defaults.xml"
if [[ ! -f "${AOSP_DEVICE_DEFAULT_COLORS}" || ! -f "${LYRO_DEVICE_DEFAULT_COLORS}" ]]; then
    echo "ERROR: AOSP DeviceDefault colors or LYRO overlay file is missing."
    exit 2
fi

while IFS= read -r resource_name; do
    [[ -z "${resource_name}" ]] && continue
    if ! grep -Eq "<color[[:space:]]+name=\"${resource_name}\"" "${AOSP_DEVICE_DEFAULT_COLORS}"; then
        echo "ERROR: AOSP source does not define the LYRO overlay resource: ${resource_name}"
        echo "The overlay must match the exact AOSP branch being built."
        exit 2
    fi
done < <(sed -n 's/.*<color name="\\([^"]*\\)".*/\\1/p' "${LYRO_DEVICE_DEFAULT_COLORS}")

mkdir -p "${AOSP_ROOT}/vendor/lyro"
cp -a "${LYRO_VENDOR_DIR}/." "${AOSP_ROOT}/vendor/lyro/"

echo "Generating LYRO's native Android boot animation..."
python3 "${REPO_ROOT}/tools/create-bootanimation.py" \
    --output "${AOSP_ROOT}/vendor/lyro/bootanimation/bootanimation.zip"

echo "Generating LYRO's native Android default wallpaper..."
python3 "${REPO_ROOT}/tools/create-lyro-wallpaper.py" \
    --output "${AOSP_ROOT}/vendor/lyro/overlay/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png"

echo "LYRO product layer copied into: ${AOSP_ROOT}/vendor/lyro"
echo "Loading AOSP build environment..."

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh

echo "Selecting LYRO target..."
lunch "${LYRO_AOSP_PRODUCT}-${LYRO_AOSP_VARIANT}"

ACTUAL_PRODUCT="$(get_build_var TARGET_PRODUCT)"
ACTUAL_VARIANT="$(get_build_var TARGET_BUILD_VARIANT)"
if [[ "${ACTUAL_PRODUCT}" != "${LYRO_AOSP_PRODUCT}" || "${ACTUAL_VARIANT}" != "${LYRO_AOSP_VARIANT}" ]]; then
    echo "ERROR: AOSP did not select the expected LYRO product."
    echo "Resolved product: ${ACTUAL_PRODUCT}"
    echo "Resolved variant: ${ACTUAL_VARIANT}"
    exit 3
fi

echo "Resolved target: ${ACTUAL_PRODUCT}-${ACTUAL_VARIANT}"

case "${MODE}" in
    --check)
        echo "Checking product and Soong module graph (m nothing)..."
        m nothing
        echo "LYRO product configuration passed the AOSP graph check."
        ;;
    --build)
        REQUIRED_MEMORY_KB=$((64 * 1024 * 1024))
        REQUIRED_DISK_KB=$((400 * 1024 * 1024))
        TOTAL_MEMORY_KB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
        FREE_DISK_KB="$(df -Pk "${AOSP_ROOT}" | awk 'NR == 2 {print $4}')"

        if [[ "${TOTAL_MEMORY_KB:-0}" -lt "${REQUIRED_MEMORY_KB}" ]]; then
            echo "ERROR: Full AOSP build needs at least 64 GiB RAM."
            echo "Detected: $((${TOTAL_MEMORY_KB:-0} / 1024 / 1024)) GiB."
            exit 4
        fi
        if [[ "${FREE_DISK_KB:-0}" -lt "${REQUIRED_DISK_KB}" ]]; then
            echo "ERROR: Full AOSP build needs at least 400 GiB free disk space."
            echo "Detected: $((${FREE_DISK_KB:-0} / 1024 / 1024)) GiB free."
            exit 4
        fi

        echo "Build host meets the basic AOSP memory and disk checks."
        echo "Starting full LYRO AOSP build..."
        m
        ;;
    *)
        echo
        echo "Integration complete. No compile was started."
        echo "Run with --check to validate the product graph."
        echo "Run with --build only on a host that meets AOSP requirements."
        ;;
esac
