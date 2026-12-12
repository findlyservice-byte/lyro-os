# LYRO OS build plan

## Milestone 0 — validate the build environment

**Modern AOSP tooling prepared.** The Android 17 GSI build path still requires a dedicated Linux x86_64 host with substantial disk and memory. It is not the build path for the legacy Grand Prime.

## Milestone 1 — Galaxy Grand Prime device research

**Candidate researched; exact handset variant still unconfirmed.**

The commercial model name is not enough to select firmware. The first configured candidate is SM-G530MU / gprimeltezt, using the available Galaxy-MSM8916 / LineageOS 14.1 device tree and MSM8916 kernel sources.

Research identified the following upstream source projects:

- Galaxy-MSM8916/android_device_samsung_gprimeltezt
- Galaxy-MSM8916/android_device_samsung_gprimelte-common
- Galaxy-MSM8916/android_device_samsung_msm8916-common
- LineageOS/android_device_samsung_qcom-common
- LineageOS/android_device_qcom_common
- Galaxy-MSM8916/android_kernel_samsung_msm8916

The common Qualcomm board configuration selects 32-bit ARMv7 / armeabi-v7a. The Android 17 ARM64 GSI is not compatible with this legacy platform.

## Milestone 2 — legacy LYRO product integration

**Initial source integration added; product build not yet run.**

Added:
- build/grand-prime.env — exact candidate model/product/architecture.
- build/legacy/local_manifests/lyro-grand-prime.xml — device trees and matching kernel projects pinned to cm-14.1.
- vendor/lyro/products/lyro_gprimeltezt.mk — device-specific product.
- vendor/lyro/lyro-grand-prime.mk — Android 7-compatible lightweight product settings.
- vendor/lyro/apps/LyroHome/Android.mk and AndroidManifest-legacy.xml — legacy app build integration.
- tools/check-grand-prime-device.sh — fail-closed exact model and source checks.
- tools/build-lyro-grand-prime.sh — source sync, integration and build.
- tools/package-lyro-grand-prime.sh — ROM ZIP, SHA-256 and source lock.
- docs/devices/SAMSUNG-GALAXY-GRAND-PRIME.md — device notes and limitations.

The launcher also has a low-RAM path that avoids a large wallpaper texture and displays a three-column app grid on constrained devices.

## Milestone 3 — confirm model and prepare vendor files

**Pending.**

1. Read the exact model code in Settings → About phone → Model number.
2. Continue only if it is SM-G530MU. Other codes must not use this product.
3. Obtain matching proprietary vendor libraries from that exact handset or exact matching stock firmware.
4. Check the source files, partition sizes and extraction manifest before building.

The build intentionally stops when the expected proprietary vendor makefile is missing. Proprietary files are not invented or silently substituted with another region's binaries.

## Milestone 4 — compile and package

**Pending a qualified legacy build environment.**

1. Use a Linux x86_64 host with JDK 8 and Google's repo.
2. Initialize the LineageOS cm-14.1 source manifest and apply LYRO's local manifest.
3. Verify the device tree and vendor files.
4. Run lunch lyro_gprimeltezt-userdebug and check that the selected product, device and architecture are correct.
5. Build with the legacy LineageOS build system.
6. Verify the ROM ZIP and checksums; publish only a clearly labelled test package.

No full ROM build has been run and no Grand Prime ZIP exists yet.

## Milestone 5 — physical-device validation

**Not started.**

A successful build is not proof of a working phone. The exact SM-G530MU must boot the candidate and pass tests for display, touch, Wi-Fi, Bluetooth, mobile network, audio, cameras, sensors, charging and sleep/wake before any support claim.

## Milestone 6 — modern GSI and emulator tracks

The Android 17 QPR2 ARM64 GSI remains a separate future target for Treble-compliant phones. The x86_64 Goldfish target remains for UI development. Neither is the correct image for the Grand Prime candidate.

## Security and release policy

Android 7.1.2 is obsolete and has outdated security. Even a successful first boot is an experimental learning release, not a secure daily-driver system. The downloads page must show only real release assets; it must not present the app APK or web preview as a complete OS.
