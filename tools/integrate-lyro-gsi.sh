#!/usr/bin/env bash
# Integrate the LYRO mobile GSI product into a pinned AOSP checkout.
# Usage: AOSP_ROOT=/path/to/aosp tools/integrate-lyro-gsi.sh [--check|--build]

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
LYRO_VENDOR_DIR="${REPO_ROOT}/vendor/lyro"
CONFIG="${REPO_ROOT}/build/aosp-gsi-source.env"
MODE="${1:-}"

[[ -f "${CONFIG}" ]] || { echo "ERROR: Missing GSI source config: ${CONFIG}"; exit 2; }
# shellcheck disable=SC1091
source "${CONFIG}"

case "${MODE}" in ""|--check|--build) ;; *) echo "Usage: $0 [--check|--build]"; exit 2;; esac

[[ -n "${AOSP_ROOT:-}" && -f "${AOSP_ROOT}/build/envsetup.sh" ]] || {
    echo "ERROR: AOSP_ROOT must point to a complete AOSP checkout."
    exit 2
}
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"

MANIFEST="${AOSP_ROOT}/.repo/manifest.xml"
[[ -f "${MANIFEST}" ]] || { echo "ERROR: AOSP manifest metadata is missing."; exit 2; }
ACTUAL_BRANCH="$(python3 - "${MANIFEST}" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
default = next((node for node in root if node.tag.rsplit("}", 1)[-1] == "default"), None)
print(default.attrib.get("revision", "") if default is not None else "")
PY
)"
ACTUAL_BRANCH="${ACTUAL_BRANCH#refs/heads/}"
[[ "${ACTUAL_BRANCH}" == "${AOSP_MANIFEST_BRANCH}" ]] || {
    echo "ERROR: Expected AOSP branch ${AOSP_MANIFEST_BRANCH}; found ${ACTUAL_BRANCH:-unknown}."
    exit 2
}
echo "Verified pinned source: ${AOSP_PLATFORM_RELEASE} (API ${AOSP_API_LEVEL})"

# AOSP's build project may be exposed at either path depending on the manifest
# checkout layout. Resolve the product file rather than assuming one layout.
GSI_PRODUCT_FILE=""
PRODUCT_REGISTRY=""
for base in "${AOSP_ROOT}/build/target/product" "${AOSP_ROOT}/build/make/target/product"; do
    if [[ -f "${base}/gsi_arm64.mk" && -f "${base}/AndroidProducts.mk" ]]; then
        GSI_PRODUCT_FILE="${base}/gsi_arm64.mk"
        PRODUCT_REGISTRY="${base}/AndroidProducts.mk"
        break
    fi
done
[[ -n "${GSI_PRODUCT_FILE}" ]] || {
    echo "ERROR: AOSP's gsi_arm64.mk product was not found."
    exit 2
}
grep -Fq "gsi_arm64.mk" "${PRODUCT_REGISTRY}" || {
    echo "ERROR: AOSP does not register gsi_arm64 in its product registry."
    exit 2
}
echo "Verified AOSP GSI product: ${GSI_PRODUCT_FILE#"${AOSP_ROOT}/"}"

[[ -f "${LYRO_VENDOR_DIR}/AndroidProducts.mk" ]] || {
    echo "ERROR: LYRO product registration is missing."
    exit 2
}

AOSP_COLORS="${AOSP_ROOT}/frameworks/base/core/res/res/values/colors_device_defaults.xml"
LYRO_COLORS="${LYRO_VENDOR_DIR}/overlay/frameworks/base/core/res/res/values/colors_device_defaults.xml"
[[ -f "${AOSP_COLORS}" && -f "${LYRO_COLORS}" ]] || {
    echo "ERROR: DeviceDefault colors or LYRO overlay are missing."
    exit 2
}
while IFS= read -r resource_name; do
    [[ -z "${resource_name}" ]] && continue
    grep -Eq "<color[[:space:]]+name=\"${resource_name}\"" "${AOSP_COLORS}" || {
        echo "ERROR: AOSP does not define LYRO overlay resource ${resource_name}."
        exit 2
    }
done < <(sed -n 's/.*<color name="\([^"]*\)".*/\1/p' "${LYRO_COLORS}")

mkdir -p "${AOSP_ROOT}/vendor/lyro"
cp -a "${LYRO_VENDOR_DIR}/." "${AOSP_ROOT}/vendor/lyro/"
python3 "${REPO_ROOT}/tools/create-bootanimation.py" \
    --output "${AOSP_ROOT}/vendor/lyro/bootanimation/bootanimation.zip"
python3 "${REPO_ROOT}/tools/create-lyro-wallpaper.py" \
    --output "${AOSP_ROOT}/vendor/lyro/overlay/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png"

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "${LYRO_AOSP_PRODUCT}-${LYRO_AOSP_VARIANT}"

RESOLVED_PRODUCT="$(get_build_var TARGET_PRODUCT)"
RESOLVED_DEVICE="$(get_build_var TARGET_DEVICE)"
RESOLVED_VARIANT="$(get_build_var TARGET_BUILD_VARIANT)"
if [[ "${RESOLVED_PRODUCT}" != "${LYRO_AOSP_PRODUCT}" ||
      "${RESOLVED_DEVICE}" != "${LYRO_AOSP_DEVICE}" ||
      "${RESOLVED_VARIANT}" != "${LYRO_AOSP_VARIANT}" ]]; then
    echo "ERROR: Wrong AOSP target selected."
    echo "Resolved: ${RESOLVED_PRODUCT}-${RESOLVED_VARIANT} (${RESOLVED_DEVICE})"
    exit 3
fi

echo "Resolved mobile target: ${RESOLVED_PRODUCT}-${RESOLVED_VARIANT} (${RESOLVED_DEVICE})"
case "${MODE}" in
    --check)
        echo "Checking GSI product and Soong module graph..."
        m nothing
        echo "LYRO ARM64 GSI product graph check passed."
        ;;
    --build)
        TOTAL_MEMORY_KB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
        FREE_DISK_KB="$(df -Pk "${AOSP_ROOT}" | awk 'NR == 2 {print $4}')"
        [[ "${TOTAL_MEMORY_KB:-0}" -ge $((64 * 1024 * 1024)) ]] || {
            echo "ERROR: Full AOSP build needs at least 64 GiB RAM."; exit 4;
        }
        [[ "${FREE_DISK_KB:-0}" -ge $((150 * 1024 * 1024)) ]] || {
            echo "ERROR: At least 150 GiB free disk is required after sync."; exit 4;
        }
        JOBS="${AOSP_BUILD_JOBS:-8}"
        [[ "${JOBS}" =~ ^[1-9][0-9]*$ ]] || { echo "ERROR: AOSP_BUILD_JOBS must be a positive integer."; exit 4; }
        m -j"${JOBS}"
        ;;
    *)
        echo "Integration complete. Use --check or --build to continue."
        ;;
esac
