# LYRO OS — Samsung Galaxy Grand Prime LTE

## Device status

**Experimental candidate only. No ROM has been built or boot-tested.**

The commercial name "Galaxy Grand Prime 4G" is not a unique hardware identifier. Samsung shipped several regional model codes and board variants. A ROM for one variant must not be installed on another.

The first researched candidate is **SM-G530MU**, codename **gprimeltezt**. This is a strong match for the 1 GB / 8 GB / Android 4.4.4 specifications you supplied, but the code on the actual handset must still be confirmed. The Galaxy-MSM8916 / LineageOS 14.1 device tree identifies that exact model and inherits the shared Grand Prime LTE / Qualcomm MSM8916 configuration:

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

## Why the Android 17 GSI is not the right build

This handset family predates Project Treble. An Android 17 ARM64 GSI cannot simply replace its original system partition: the phone needs its own legacy boot/kernel configuration, partition layout, hardware device tree and matching vendor libraries.

For the researched SM-G530MU candidate, the available device-specific base is **LineageOS 14.1 (Android 7.1.2)**. LYRO is being prepared as a lightweight device-specific product on that base, not as the modern GSI used for newer Treble phones.

## Variant safety gate

The build scripts accept only:

- Model: **SM-G530MU**
- Device: **gprimeltezt**
- Build target: **lyro_gprimeltezt-userdebug**
- Architecture: **arm / armeabi-v7a**

Before building, set the environment variable LYRO_SAMSUNG_MODEL to SM-G530MU. If the real phone reports any other model code (for example SM-G530Y, SM-G530M, SM-G530H or another regional variant), the build script stops. A separate device tree and kernel/vendor validation would be needed for that variant.

Find the code under **Settings → About phone → Model number**. The marketing name, RAM and storage are not enough to safely select a firmware image.

## Build preparation

1. Use a Linux x86_64 build host with JDK 8 and Google's repo tool.
2. Set LYRO_SAMSUNG_MODEL=SM-G530MU.
3. Run bash tools/check-grand-prime-device.sh.
4. Prepare the three required proprietary vendor sets: the gprimeltezt-specific, gprimelte-common shared, and msm8916-common chipset files. Check their source firmware and compatibility for the exact SM-G530MU hardware. The build intentionally stops if any required vendor makefile is absent.
5. Run bash tools/build-lyro-grand-prime.sh.

The pinned local manifest contains the Galaxy-MSM8916 / LineageOS 14.1 device trees and kernel. The project does not copy proprietary binaries into this repository.

## Limits

Android 7.1.2 is an old, unsupported platform with outdated security patches. Even after a successful compile, the image would be an experimental learning build, not a secure daily-use system. No install/flash instructions should be followed until the exact model is confirmed, the resulting ZIP is inspected, and the ROM boots on that exact phone with Wi-Fi, mobile network, audio, cameras, sensors, charging and sleep/wake tested.
