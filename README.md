# LYRO OS

**LYRO OS** is an independent mobile operating-system project built on the Android Open Source Project (AOSP), with its own product identity and user experience.

The primary release target is now a **64-bit ARM Generic System Image (GSI) for compatible Android phones**. The x86_64 emulator product is retained only as a secondary development target. A GSI is not a universal ROM: support depends on the exact phone and its vendor implementation.

## Project status

- [x] LYRO product layer, native Home, first-run setup, branded Settings, overlays and boot artwork.
- [x] Android API 35 app smoke tests: Setup, Home and Settings navigation passed in an emulator.
- [x] AOSP release pinned to Android 17 QPR2 (`android17-qpr2-release`, SDK 37.2).
- [x] ARM64 GSI product added: `lyro_gsi_arm64-userdebug`, based on AOSP `gsi_arm64`.
- [x] Dedicated mobile GSI integration, build, packaging and GitHub Release workflow added.
- [x] Downloads page now looks only for the LYRO ARM64 GSI release assets.
- [ ] Run the GSI product graph check (`m nothing`) on a fully synced AOSP tree.
- [ ] Complete the first full ARM64 GSI build and validate its boot on a compatible physical phone.
- [ ] Confirm compatibility for a named phone model and regional variant.
- [ ] Publish the first verified mobile GSI package.

> **Current reality:** the repository contains the LYRO product layer and mobile build/release tooling. It does not yet contain a built GSI image. The standalone Home APK and browser preview are not the complete operating system.

## Why AOSP source is not stored here

AOSP is a multi-repository source tree managed by Google's `repo` tool. LYRO keeps its own product code here and downloads the exact pinned AOSP revision into a separate build workspace.

## Mobile target

The first mobile product is:

- AOSP base: `gsi_arm64`
- LYRO product: `lyro_gsi_arm64`
- Architecture: ARM64
- Build variant: `userdebug`
- AOSP branch: `android17-qpr2-release`

The GSI system partition contains LYRO's Android framework/product experience. It does **not** contain the phone-specific bootloader, kernel, vendor partition, modem firmware or recovery image. Those components stay device-specific.

### GSI compatibility requirements

A phone must be ARM64, fully Project Treble-compliant, originally launched with Android 9 (API 28) or newer, and have an unlockable and already-unlocked bootloader. The device's VNDK level, partition layout, AVB configuration and manufacturer-specific installation procedure must also be checked.

A GSI for the wrong device/version can leave a phone unable to boot. Installation can erase data and affect warranty. Do not install a GSI on an unverified phone. Keep its original manufacturer firmware and a recovery method. The first LYRO image will be a development build, not a production-signed or CTS-certified daily-use release.

See Google's [GSI overview and compatibility requirements](https://developer.android.com/topic/generic-system-image) and [GSI release information](https://developer.android.com/topic/generic-system-image/releases).

## Build a complete LYRO mobile GSI

The AOSP source/build environment needs a dedicated Linux x86_64 host. Plan for about **64 GiB RAM and 400 GiB free disk before source sync**; the LYRO preflight retains at least 150 GiB for generated build output. A normal free GitHub-hosted runner or the small Codespace used for app development is not enough.

Install Google's `repo` launcher and AOSP host prerequisites on a suitable builder, clone this repository, then run:

```bash
bash tools/check-aosp-build-host.sh /mnt/aosp/lyro-workspace --before-sync
AOSP_ROOT=/mnt/aosp/lyro-workspace \
  AOSP_SYNC_JOBS=4 AOSP_BUILD_JOBS=8 \
  bash tools/build-lyro-gsi.sh
```

The mobile build pipeline:
1. Checks the build host.
2. Initializes or verifies the pinned Android 17 QPR2 AOSP manifest.
3. Syncs AOSP using `repo sync`.
4. Integrates LYRO into the registered `gsi_arm64` target.
5. Checks that AOSP resolves `lyro_gsi_arm64-userdebug` to `gsi_arm64`.
6. Builds the ARM64 system image.
7. Packages the GSI, exact source manifest and SHA-256 checksums under `dist/`.

The secondary x86_64 emulator build remains available through `tools/build-lyro-aosp.sh`; it is not the mobile download target.

## Official downloads

- **[LYRO downloads page](https://findlyservice-byte.github.io/lyro-os/download.html)** — displays real GSI files only after they're published (GitHub Pages must be enabled once).
- **[GitHub Releases](https://github.com/findlyservice-byte/lyro-os/releases)** — actual release assets.

The mobile package is named `LYRO-OS-Android-17-QPR2-GSI-ARM64-userdebug.zip`. It includes `system.img`, optional GSI system partitions if AOSP produces them, the exact `manifest-lock.xml`, build information and SHA-256 checksums. If the ZIP exceeds GitHub's per-asset limit, it is split into numbered parts.

The manual release workflow uses a self-hosted Linux x64 runner labelled `lyro-aosp-builder`. That runner must meet the AOSP resource requirements. No complete build has been run on such a machine yet, and no GSI release exists today.

## Interactive preview

The browser-based interface preview is in [`preview/index.html`](preview/index.html). It is only a design preview, not an installed Android system. GitHub Pages must be enabled under **Settings → Pages → Source: GitHub Actions** before the preview and download page are publicly served.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Build plan](docs/BUILD-PLAN.md)
- [AOSP build guide](build/BUILDING-LYRO.md)

## Principles

1. Build a mobile operating system, not an app-only launcher.
2. AOSP foundation with LYRO-owned product configuration and original UX.
3. No universal device compatibility claims without real-device validation.
4. No fake integrations or functionality claims without implementation and tests.
