#!/usr/bin/env bash
# Fail closed unless the selected Samsung model is the researched SM-G530MU.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$(dirname -- "${SCRIPT_DIR}")" && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/grand-prime.env"

MODEL="${LYRO_SAMSUNG_MODEL:-}"
if [[ -z "${MODEL}" ]]; then
    echo "ERROR: Exact Samsung model code is required."
    echo "Read Settings > About phone > Model number."
    echo "Confirmed LYRO device profile: ${GP_MODEL} (${GP_DEVICE})."
    exit 2
fi

if [[ "${MODEL^^}" != "${GP_MODEL}" ]]; then
    echo "ERROR: ${MODEL} is not supported by this candidate profile."
    echo "Configured device profile: ${GP_MODEL} (${GP_DEVICE})."
    echo "Do not build or install this ROM for another Grand Prime variant."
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
        "device/samsung/msm8916-common/board/kernel.mk"
        "device/samsung/qcom-common/BoardConfigCommon.mk"
        "kernel/samsung/msm8916/Makefile"
        "kernel/samsung/msm8916/arch/arm/configs/${GP_KERNEL_DEFCONFIG}"
    )
    for relative in "${required_files[@]}"; do
        [[ -s "${AOSP_ROOT}/${relative}" ]] || {
            echo "ERROR: Required source is missing: ${relative}"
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
    grep -Fq "TARGET_KERNEL_VARIANT_CONFIG := ${GP_KERNEL_DEFCONFIG}" "${AOSP_ROOT}/device/samsung/gprimeltezt/BoardConfig.mk" || {
        echo "ERROR: Device tree does not select the SM-G530MU kernel variant configuration."
        exit 5
    }
    grep -Fq "TARGET_KERNEL_SOURCE := kernel/samsung/msm8916" "${AOSP_ROOT}/device/samsung/msm8916-common/board/kernel.mk" || {
        echo "ERROR: Shared board configuration does not point to the matching MSM8916 kernel."
        exit 5
    }
    grep -Fq "TARGET_KERNEL_CONFIG := msm8916_sec_defconfig" "${AOSP_ROOT}/device/samsung/msm8916-common/board/kernel.mk" || {
        echo "ERROR: Shared board configuration is missing the expected MSM8916 base defconfig."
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
    grep -Fq "${GP_DEVICE}" "${AOSP_ROOT}/device/samsung/gprimeltezt/BoardConfig.mk" || {
        echo "ERROR: BoardConfig does not assert the configured device."
        exit 5
    }

    if [[ "${3:-}" == "--require-vendor" ]]; then
        for vendor_file in "${GP_VENDOR_FILE}" "${GP_COMMON_VENDOR_FILE}" "${GP_SOC_VENDOR_FILE}"; do
            [[ -s "${AOSP_ROOT}/${vendor_file}" ]] || {
                echo "ERROR: Matching proprietary vendor files are missing:"
                echo "  ${vendor_file}"
                echo "Extract them only from the exact supported handset/stock firmware."
                exit 6
            }
        done
    fi

    echo "SM-G530MU device tree, ARM ABI and kernel configuration checks passed."
fi
