# LYRO OS — Samsung Galaxy Grand Prime LTE

## Device status

**Exact handset confirmed: SM-G530MU. ROM remains experimental; no complete image has been built or boot-tested.**

The commercial name "Galaxy Grand Prime 4G" is not a unique hardware identifier. Samsung shipped several regional model codes and board variants. A ROM for one variant must not be installed on another.

The confirmed handset is **SM-G530MU**, codename **gprimeltezt**. Its upstream device tree lists the 1 GB / 8 GB / Android 4.4.4 specification and the Galaxy-MSM8916 / LineageOS 14.1 device tree identifies that exact model and inherits the shared Grand Prime LTE / Qualcomm MSM8916 configuration:

- [Device-specific tree for SM-G530MU](https://github.com/Galaxy-MSM8916/android_device_samsung_gprimeltezt)
- [Shared Grand Prime LTE device tree](https://github.com/Galaxy-MSM8916/android_device_samsung_gprimelte-common)
- [Shared Qualcomm MSM8916 device tree](https://github.com/Galaxy-MSM8916/android_device_samsung_msm8916-common)
- [MSM8916 kernel](https://github.com/Galaxy-MSM8916/android_kernel_samsung_msm8916)

The device README lists the 1 GB / 8 GB / Android 4.4.4 configuration. The SM-G530MU product definition sets the device codename and exact model identifier. Its board selects the **32-bit ARM / armeabi-v7a / ARMv7-A NEON** software target, so LYRO must be built as a 32-bit device-specific ROM rather than an ARM64 GSI.

## Proprietary vendor binary warning

The current upstream `gprimeltezt/proprietary-files.txt` header refers to a G530FZ firmware package. That is a different model code from SM-G530MU. The device-tree source alone therefore does **not** prove that the listed proprietary camera, radio, audio or sensor binaries are correct for the MU variant.

LYRO's build requires both:
- `vendor/samsung/gprimeltezt/gprimeltezt-vendor.mk`
- `vendor/samsung/gprimelte-common/gprimelte-common-vendor.mk`
- `vendor/samsung/msm8916-common/msm8916-common-vendor.mk`

All three must be populated with components whose provenance and compatibility have been checked for the exact SM-G530MU hardware and matching common platform. Do not substitute G530FZ or unrelated J500H binaries merely because old shared device trees list them. The build is stopped if any required vendor makefile is missing; a successful compile would still need hardware testing.

## Stock-firmware provenance still required

A public firmware index lists several stock releases specifically labelled **SM-G530MU**, including New Zealand build **G530MUUHU1AQF1** (Android 4.4.4, June 2017), Brazil carrier builds **G530MUVJS1AQE2**, and Panama build **G530MUUHS1AQE1** (May 2017). These are candidate provenance records only, not approved vendor-blob sources.

The correct package must match the handset's original sales region/carrier and its full firmware identity. Do not mix modem, radio, camera, audio or sensor files across regional packages. The current upstream proprietary-file list mentions a different model family, so no candidate above is treated as verified until its contents, build properties and blob hashes are reviewed against the SM-G530MU. The firmware index is a third-party catalogue, not Samsung support: [SamMobile SM-G530MU firmware index](https://www.sammobile.com/samsung/galaxy-grand-prime/firmware/).

No proprietary firmware has been imported into this repository, and this note does not authorize flashing a firmware package.

## Why the Android 17 GSI is not the right build

This handset family predates Project Treble. An Android 17 ARM64 GSI cannot simply replace its original system partition: the phone needs its own legacy boot/kernel configuration, partition layout, hardware device tree and matching vendor libraries.

For the researched SM-G530MU candidate, the available device-specific base is **LineageOS 14.1 (Android 7.1.2)**. LYRO is being prepared as a lightweight device-specific product on that base, not as the modern GSI used for newer Treble phones.

## Variant safety gate

The build scripts accept only:

- Model: **SM-G530MU**
- Device: **gprimeltezt**
- Build target: **lyro_gprimeltezt-userdebug**
- Architecture: **arm / armeabi-v7a**

The user's handset has been confirmed as SM-G530MU. The build still requires LYRO_SAMSUNG_MODEL=SM-G530MU as an explicit model gate. If any other phone is used, including another Grand Prime regional variant, the build script stops. A separate device tree and kernel/vendor validation would be needed for that variant.

## Build preparation

1. Use a Linux x86_64 build host with JDK 8 and Google's repo tool.
2. Set LYRO_SAMSUNG_MODEL=SM-G530MU.
3. Run bash tools/check-grand-prime-device.sh.
4. Use tools/extract-grand-prime-vendor.sh with GP_VENDOR_SOURCE=adb for a connected SM-G530MU, or point GP_VENDOR_SOURCE to an extracted stock-system directory whose build.prop identifies SM-G530MU.
5. Review the extractor output, especially unresolved and hash-mismatched proprietary blobs. Existing upstream lists mention other Samsung firmware revisions; do not assume those components are interchangeable.
6. Confirm the three makefiles exist, then run bash tools/build-lyro-grand-prime.sh.

The pinned local manifest contains the Galaxy-MSM8916 / LineageOS 14.1 device trees and kernel. The project does not copy proprietary binaries into this repository.

## Limits

Android 7.1.2 is an old, unsupported platform with outdated security patches. Even after a successful compile, the image would be an experimental learning build, not a secure daily-use system. No install/flash instructions should be followed until the proprietary blobs are verified, the resulting ZIP is inspected, and the ROM boots on this exact phone with Wi-Fi, mobile network, audio, cameras, sensors, charging and sleep/wake tested.
