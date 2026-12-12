# LYRO OS

**LYRO OS** is an independent mobile operating-system project with its own product identity and user experience, built on Android Open Source components.

## First physical-device candidate: Samsung Galaxy Grand Prime LTE

The first legacy port is being prepared for the **Samsung Galaxy Grand Prime LTE**, but the commercial name and memory/storage specifications do not identify a unique Samsung variant.

The only researched candidate currently configured in this repository is:

- Exact model: **SM-G530MU**
- Device codename: **gprimeltezt**
- Source base: **LineageOS 14.1 / Android 7.1.2**
- Architecture: **32-bit ARMv7 (armeabi-v7a)**
- Platform family: Qualcomm MSM8916 / Snapdragon 410
- Memory profile: low-RAM mode, intended for 1 GB devices

The physical handset's model code has now been confirmed as **SM-G530MU**. The upstream device tree matches that specific model; this does not make other Grand Prime 4G variants compatible. The build scripts still require LYRO_SAMSUNG_MODEL=SM-G530MU and stop for any different code.

Device notes and source references: [Samsung Galaxy Grand Prime port](docs/devices/SAMSUNG-GALAXY-GRAND-PRIME.md).

## Project status

See the dated [LYRO OS status report](docs/STATUS.md) for the verified state, CI results and remaining requirements for the SM-G530MU ROM.

- [x] LYRO Home, first-run Setup, branded Settings and original UI resources.
- [x] Legacy Android 7 build module and manifest added for LYRO Home.
- [x] Device-specific product profile added for candidate SM-G530MU.
- [x] Pinned LineageOS 14.1 manifest entries for the Grand Prime device trees and kernel.
- [x] Model guard added to prevent selecting a different Grand Prime variant by mistake.
- [x] Low-RAM launcher path added: avoid loading large wallpaper textures and use a 3-column app grid.
- [x] Legacy build and packaging scripts added.
- [x] Confirm the physical phone's exact model code: SM-G530MU.
- [ ] Extract and review proprietary vendor files from this handset or exact matching stock firmware.
- [ ] Complete a full LineageOS 14.1 build.
- [ ] Boot and test the resulting ROM on that exact phone.
- [ ] Publish a test ZIP only after build and package validation.

> **Current reality:** the repository contains preparation and build tooling for the SM-G530MU candidate. No Grand Prime ROM has been compiled, booted or published yet. The preview and standalone launcher APK are not a complete OS.

## Why this phone needs a separate legacy port

The Grand Prime generation predates Project Treble, so the Android 17 ARM64 GSI pipeline is not the correct route for this handset. LYRO now has a separate, device-specific legacy product based on the older community source tree. It requires the device's matching kernel, partition configuration and proprietary hardware libraries; a generic ARM64 GSI cannot replace those parts.

The modern Android 17 QPR2 ARM64 GSI build is retained as a separate future target for compatible Treble phones. **It is not the download for the Galaxy Grand Prime.**

## Build the SM-G530MU candidate

Use a dedicated Linux x86_64 build host with JDK 8 and Google's repo launcher. The source branch is LineageOS cm-14.1; this is an old Android 7.1.2 development base, not a modern security-maintained release.

The exact device model is confirmed. To prepare proprietary files from a connected SM-G530MU, the new helper tools/extract-grand-prime-vendor.sh can use adb; it can also accept an extracted stock-system directory whose build.prop identifies SM-G530MU. Set GP_VENDOR_SOURCE=adb or point it at that directory. The extraction helper keeps the MSM8916, Grand Prime common and model-specific layers separate.

A manual release workflow is also defined in [.github/workflows/lyro-grand-prime-test.yml](.github/workflows/lyro-grand-prime-test.yml). It requires a dedicated self-hosted Linux builder labelled lyro-g530mu-builder, JDK 8, the repo launcher and a persistent source checkout containing the three correctly sourced vendor sets. The push-triggered workflow check only validates this automation; it does not compile Android. The ROM build is not run on the standard GitHub-hosted runner.

The build script checks the exact device tree, 32-bit ARM board configuration, kernel source and the actual ARM kernel defconfig. It intentionally stops unless all three required vendor makefiles exist: the gprimeltezt-specific, gprimelte-common and msm8916-common layers. Review the extraction log and unresolved/hash-mismatched files carefully: upstream blob lists contain references to other Samsung firmware versions, so extraction alone is not proof that every hardware binary is correct.

Packaging creates LYRO-OS-Grand-Prime-SM-G530MU-test.zip, a SHA-256 file and a locked source manifest. A successful compile alone does not mean the ROM boots or that Wi-Fi, mobile network, cameras, audio and sensors work.

See the [Grand Prime build guide](docs/devices/SAMSUNG-GALAXY-GRAND-PRIME.md).

## Legacy security warning

Android 7.1.2 is obsolete and no longer receives current Android security fixes. Even after the first successful boot, this port must be treated as an experimental learning build, not as a secure daily-use phone system. No flash/install instructions or device-support claim will be published until the exact model and real-device tests are complete.

## Other development targets

- **Modern GSI:** lyro_gsi_arm64-userdebug, Android 17 QPR2, for compatible Treble ARM64 devices only. Not compatible with the legacy Grand Prime candidate.
- **Emulator:** lyro_x86_64-userdebug, for interface testing only; it is not a mobile ROM.

## Official downloads

- [LYRO downloads page](https://findlyservice-byte.github.io/lyro-os/download.html) — displays the Grand Prime test package only after an actual release is published.
- [GitHub Releases](https://github.com/findlyservice-byte/lyro-os/releases) — official release assets.

There is currently **no Grand Prime ROM ZIP available**. Do not download or flash an image intended for a different phone or variant.

## Interactive preview

The browser-based interface preview is in [preview/index.html](preview/index.html). It is only a design preview, not an installed Android system. GitHub Pages must be enabled under **Settings → Pages → Source: GitHub Actions** before the preview and download page are publicly served.

## Principles

1. Build a mobile operating system, not an app-only launcher.
2. Keep device-specific kernels and vendor components matched to exact hardware.
3. No universal compatibility claims without real-device validation.
4. No fake integrations or functionality claims without implementation and tests.
