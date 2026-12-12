#!/usr/bin/env bash
# Sync LineageOS 14.1, validate the SM-G530MU device tree and build LYRO.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$(dirname -- "${SCRIPT_DIR}")" && pwd)"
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
    echo "ERROR: The legacy build requires a Linux x86_64 host."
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

# Fail before a potentially very large repo sync when the three required
# proprietary vendor layers are absent and no exact-model source is available.
VENDOR_FILES_READY=1
for vendor_file in "${GP_VENDOR_FILE}" "${GP_COMMON_VENDOR_FILE}" "${GP_SOC_VENDOR_FILE}"; do
    if [[ ! -s "${AOSP_ROOT}/${vendor_file}" ]]; then
        VENDOR_FILES_READY=0
    fi
done

if [[ "${VENDOR_FILES_READY}" != "1" ]]; then
    GP_VENDOR_SOURCE="${GP_VENDOR_SOURCE:-}"
    if [[ -z "${GP_VENDOR_SOURCE}" ]]; then
        echo "ERROR: The three SM-G530MU proprietary vendor layers are not ready."
        echo "Provide GP_VENDOR_SOURCE=adb for an authorized SM-G530MU,"
        echo "or GP_VENDOR_SOURCE=/path/to/extracted-stock-system for matching stock firmware."
        echo "LYRO stops here instead of downloading the full Android source tree first."
        exit 8
    fi

    if [[ "${GP_VENDOR_SOURCE}" == "adb" ]]; then
        command -v adb >/dev/null 2>&1 || {
            echo "ERROR: adb is required when GP_VENDOR_SOURCE=adb."
            exit 8
        }
        DEVICE_STATE="$(adb get-state 2>/dev/null || true)"
        [[ "${DEVICE_STATE}" == "device" ]] || {
            echo "ERROR: No authorized Android device is connected through adb."
            exit 8
        }
        DEVICE_MODEL="$(adb shell getprop ro.product.model | tr -d '\r')"
        [[ "${DEVICE_MODEL^^}" == "${GP_MODEL}" ]] || {
            echo "ERROR: Connected phone reports '${DEVICE_MODEL}', expected ${GP_MODEL}."
            exit 8
        }
    else
        [[ -d "${GP_VENDOR_SOURCE}" ]] || {
            echo "ERROR: GP_VENDOR_SOURCE is not a directory: ${GP_VENDOR_SOURCE}"
            exit 8
        }
        GP_VENDOR_SOURCE="$(cd -- "${GP_VENDOR_SOURCE}" && pwd)"
        BUILD_PROP=""
        for candidate in "${GP_VENDOR_SOURCE}/build.prop" \
                         "${GP_VENDOR_SOURCE}/system/build.prop" \
                         "${GP_VENDOR_SOURCE}/system/system/build.prop"; do
            if [[ -s "${candidate}" ]]; then
                BUILD_PROP="${candidate}"
                break
            fi
        done
        [[ -n "${BUILD_PROP}" ]] || {
            echo "ERROR: No build.prop was found in GP_VENDOR_SOURCE."
            exit 8
        }
        SOURCE_MODEL="$(sed -n 's/^ro\.product\.model=//p' "${BUILD_PROP}" | head -n 1 | tr -d '\r')"
        [[ "${SOURCE_MODEL^^}" == "${GP_MODEL}" ]] || {
            echo "ERROR: Stock source reports '${SOURCE_MODEL}', expected ${GP_MODEL}."
            exit 8
        }
        export GP_VENDOR_SOURCE
    fi
fi

cd "${AOSP_ROOT}"

if [[ -d "${AOSP_ROOT}/.repo" ]]; then
    [[ -f "${AOSP_ROOT}/.repo/manifest.xml" ]] || {
        echo "ERROR: Existing source has no resolved repo manifest."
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

echo "Syncing LineageOS 14.1 and the pinned Galaxy-MSM8916 device/kernel projects..."
repo sync -c -j"${SYNC_JOBS}"

# Vendor extraction is optional because the build host may not have the phone connected.
# When GP_VENDOR_SOURCE is set to "adb" or a verified stock system directory, extract
# the device, Grand Prime common and MSM8916 common files separately.
if [[ -n "${GP_VENDOR_SOURCE:-}" ]]; then
    AOSP_ROOT="${AOSP_ROOT}" \
    LYRO_SAMSUNG_MODEL="${LYRO_SAMSUNG_MODEL}" \
    GP_VENDOR_SOURCE="${GP_VENDOR_SOURCE}" \
        bash "${REPO_ROOT}/tools/extract-grand-prime-vendor.sh"
fi

LYRO_SAMSUNG_MODEL="${LYRO_SAMSUNG_MODEL}" \
    bash "${REPO_ROOT}/tools/check-grand-prime-device.sh" \
    --source-tree "${AOSP_ROOT}" --require-vendor

LEGACY_WALLPAPER="${REPO_ROOT}/vendor/lyro/legacy/overlay/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png"
python3 "${REPO_ROOT}/tools/create-lyro-wallpaper.py" \
    --width 270 --height 480 --output "${LEGACY_WALLPAPER}"

LEGACY_BOOTANIMATION="${REPO_ROOT}/vendor/lyro/bootanimation/bootanimation.zip"
python3 "${REPO_ROOT}/tools/create-bootanimation.py" \
    --width 270 --height 480 --fps 24 --frames 24 \
    --output "${LEGACY_BOOTANIMATION}"

# The legacy build runs in a separate LineageOS checkout. Copy the complete
# LYRO vendor project so AndroidProducts.mk and vendorsetup.sh are discovered.
mkdir -p "${AOSP_ROOT}/vendor"
rm -rf "${AOSP_ROOT}/vendor/lyro"
cp -a "${REPO_ROOT}/vendor/lyro" "${AOSP_ROOT}/vendor/lyro"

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
