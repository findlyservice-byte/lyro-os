#!/usr/bin/env bash
# Validate the selected Samsung Grand Prime model before any build/package step.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$(dirname -- "${SCRIPT_DIR}")" && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/grand-prime.env"

MODEL="${LYRO_SAMSUNG_MODEL:-}"
if [[ -z "${MODEL}" ]]; then
    echo "ERROR: Exact Samsung model code is required."
    echo "Read Settings > About phone > Model number."
    echo "The researched 1 GB / 8 GB / Android 4.4.4 candidate is ${GP_MODEL} (${GP_DEVICE})."
    exit 2
fi

if [[ "${MODEL^^}" != "${GP_MODEL}" ]]; then
    echo "ERROR: ${MODEL} is not the model supported by this candidate profile."
    echo "Configured candidate: ${GP_MODEL} (${GP_DEVICE})."
    echo "Do not build or flash this image for another Grand Prime variant."
    exit 3
fi

echo "Model gate passed: ${GP_MODEL} -> ${GP_DEVICE}"
echo "Target platform: ${GP_PLATFORM_RELEASE}; architecture: ${GP_ARCH}/${GP_CPU_ABI}"

if [[ "${1:-}" == "--source-tree" ]]; then
    AOSP_ROOT="${2:-}"
    [[ -n "${AOSP_ROOT}" && -f "${AOSP_ROOT}/build/envsetup.sh" ]] || {
        echo "ERROR: --source-tree requires a complete LineageOS checkout."
        exit 4
    }
    AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"

    required_files=(
        "device/samsung/gprimeltezt/lineage.mk"
        "device/samsung/gprimeltezt/BoardConfig.mk"
        "device/samsung/gprimeltezt/device.mk"
        "device/samsung/gprimelte-common/BoardConfigCommon.mk"
        "device/samsung/msm8916-common/BoardConfigCommon.mk"
        "device/samsung/qcom-common/BoardConfigCommon.mk"
        "kernel/samsung/msm8916/Makefile"
        "kernel/samsung/msm8916/arch/arm/configs/${GP_KERNEL_DEFCONFIG}"
    )
    for relative in "${required_files[@]}"; do
        [[ -s "${AOSP_ROOT}/${relative}" ]] || {
            echo "ERROR: Required device source is missing: ${relative}"
            exit 5
        }
    done

    grep -Fq "PRODUCT_DEVICE := ${GP_DEVICE}" "${AOSP_ROOT}/device/samsung/gprimeltezt/lineage.mk" || {
        echo "ERROR: Device tree does not identify ${GP_DEVICE}."
        exit 5
    }
    grep -Fq "PRODUCT_MODEL := ${GP_MODEL}" "${AOSP_ROOT}/device/samsung/gprimeltezt/lineage.mk" || {
        echo "ERROR: Device tree model is not ${GP_MODEL}."
        exit 5
    }
    grep -Fq "${GP_KERNEL_DEFCONFIG}" "${AOSP_ROOT}/device/samsung/gprimeltezt/BoardConfig.mk" || {
        echo "ERROR: Device tree does not select the expected kernel defconfig."
        exit 5
    }
    grep -Fq "${GP_DEVICE}" "${AOSP_ROOT}/device/samsung/gprimeltezt/BoardConfig.mk" || {
        echo "ERROR: BoardConfig does not assert the selected device."
        exit 5
    }
    grep -Fq "TARGET_ARCH := arm" "${AOSP_ROOT}/device/samsung/qcom-common/BoardConfigCommon.mk" || {
        echo "ERROR: Expected the legacy 32-bit ARM board configuration."
        exit 5
    }
    grep -Fq "TARGET_CPU_ABI := armeabi-v7a" "${AOSP_ROOT}/device/samsung/qcom-common/BoardConfigCommon.mk" || {
        echo "ERROR: Expected armeabi-v7a ABI."
        exit 5
    }
    grep -Fq "TARGET_ARCH_VARIANT := armv7-a-neon" "${AOSP_ROOT}/device/samsung/qcom-common/BoardConfigCommon.mk" || {
        echo "ERROR: Expected ARMv7-A NEON target."
        exit 5
    }

    if [[ "${3:-}" == "--require-vendor" ]]; then
        [[ -s "${AOSP_ROOT}/${GP_COMMON_VENDOR_FILE}" ]] || {
            echo "ERROR: Shared Grand Prime LTE vendor files are missing:"
            echo "  ${GP_COMMON_VENDOR_FILE}"
            echo "Sync the pinned TheMuppets vendor project and re-check the checkout."
            exit 6
        }
        [[ -s "${AOSP_ROOT}/${GP_VENDOR_FILE}" ]] || {
            echo "ERROR: SM-G530MU-specific proprietary vendor files are missing:"
            echo "  ${GP_VENDOR_FILE}"
            echo "Extract them from the exact SM-G530MU handset or matching stock firmware."
            echo "Do not substitute blobs from SM-G530FZ or another Grand Prime variant."
            exit 6
        }
    fi

    echo "Device tree, ARM ABI and kernel source checks passed."
fi
