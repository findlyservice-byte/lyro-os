#!/usr/bin/env bash
# Extract the exact SM-G530MU proprietary files into the three legacy vendor layers.
# No proprietary binaries are added to the LYRO source repository.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$(dirname -- "${SCRIPT_DIR}")" && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/grand-prime.env"

MODEL="${LYRO_SAMSUNG_MODEL:-}"
if [[ "${MODEL^^}" != "${GP_MODEL}" ]]; then
    echo "ERROR: LYRO_SAMSUNG_MODEL must be exactly ${GP_MODEL}."
    exit 2
fi

AOSP_ROOT="${AOSP_ROOT:-}"
[[ -n "${AOSP_ROOT}" && -f "${AOSP_ROOT}/build/envsetup.sh" ]] || {
    echo "ERROR: AOSP_ROOT must point to a complete LineageOS 14.1 source checkout."
    exit 3
}
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"

SOURCE="${GP_VENDOR_SOURCE:-adb}"
if [[ "${SOURCE}" == "adb" ]]; then
    command -v adb >/dev/null 2>&1 || {
        echo "ERROR: adb is required when GP_VENDOR_SOURCE=adb."
        exit 4
    }
    DEVICE_STATE="$(adb get-state 2>/dev/null || true)"
    [[ "${DEVICE_STATE}" == "device" ]] || {
        echo "ERROR: No authorized Android device is connected through adb."
        exit 4
    }
    DEVICE_MODEL="$(adb shell getprop ro.product.model | tr -d '\r')"
    [[ "${DEVICE_MODEL^^}" == "${GP_MODEL}" ]] || {
        echo "ERROR: Connected phone reports '${DEVICE_MODEL}', expected ${GP_MODEL}."
        exit 5
    }
else
    [[ -d "${SOURCE}" ]] || {
        echo "ERROR: GP_VENDOR_SOURCE must be 'adb' or an extracted stock system directory."
        exit 4
    }
    SOURCE="$(cd -- "${SOURCE}" && pwd)"
    BUILD_PROP=""
    for candidate in "${SOURCE}/build.prop" "${SOURCE}/system/build.prop" "${SOURCE}/system/system/build.prop"; do
        if [[ -s "${candidate}" ]]; then
            BUILD_PROP="${candidate}"
            break
        fi
    done
    [[ -n "${BUILD_PROP}" ]] || {
        echo "ERROR: Cannot find build.prop in GP_VENDOR_SOURCE."
        exit 5
    }
    SOURCE_MODEL="$(sed -n 's/^ro\.product\.model=//p' "${BUILD_PROP}" | head -n 1 | tr -d '\r')"
    [[ "${SOURCE_MODEL^^}" == "${GP_MODEL}" ]] || {
        echo "ERROR: Vendor source reports model '${SOURCE_MODEL}', expected ${GP_MODEL}."
        exit 5
    }
fi

# The upstream extraction scripts split blobs into:
# 1) shared Qualcomm MSM8916 board files,
# 2) shared Galaxy Grand Prime LTE files,
# 3) SM-G530MU-specific files.
# Run each stage separately so one stage cannot silently stand in for another.
if [[ "${SOURCE}" == "adb" ]]; then
    SOURCE_ARGS=()
else
    SOURCE_ARGS=(-p "${SOURCE}")
fi

(
    cd "${AOSP_ROOT}/device/samsung/msm8916-common"
    unset DEVICE DEVICE_COMMON
    export SETUP_BOARD_COMMON_DIR=1
    export SETUP_DEVICE_COMMON_DIR=0
    export SETUP_DEVICE_DIR=0
    bash ./extract-files.sh "${SOURCE_ARGS[@]}"
)

(
    cd "${AOSP_ROOT}/device/samsung/gprimelte-common"
    unset DEVICE
    export SETUP_BOARD_COMMON_DIR=0
    export SETUP_DEVICE_COMMON_DIR=1
    export SETUP_DEVICE_DIR=0
    bash ./extract-files.sh "${SOURCE_ARGS[@]}"
)

(
    cd "${AOSP_ROOT}/device/samsung/gprimeltezt"
    export SETUP_BOARD_COMMON_DIR=0
    export SETUP_DEVICE_COMMON_DIR=0
    export SETUP_DEVICE_DIR=1
    bash ./extract-files.sh "${SOURCE_ARGS[@]}"
)

for vendor_file in "${GP_VENDOR_FILE}" "${GP_COMMON_VENDOR_FILE}" "${GP_SOC_VENDOR_FILE}"; do
    [[ -s "${AOSP_ROOT}/${vendor_file}" ]] || {
        echo "ERROR: Extraction did not produce ${vendor_file}."
        exit 6
    }
done

echo "Extraction ran against the source reporting ${GP_MODEL}; all three vendor makefiles exist."
echo "Review extraction output and every unresolved or hash-mismatched blob before compiling."
echo "The legacy upstream blob lists include references to other Samsung firmware versions."
echo "Proprietary binaries remain in the build workspace and are not committed to LYRO."
