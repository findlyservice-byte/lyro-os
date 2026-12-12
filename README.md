# LYRO OS

**LYRO OS** is an independent mobile operating-system project built on the Android Open Source Project (AOSP), with its own product identity and user experience.

The first supported target is a **64-bit x86_64 Android Emulator**. This is a real AOSP product target, not a launcher APK presented as a complete OS. Physical-device support is a separate future milestone and is not included in emulator images.

## Project status

- [x] LYRO product layer, native Home, first-run setup and branded Settings.
- [x] Android API 35 emulator smoke test: setup, Home, Settings entry and Back navigation passed.
- [x] AOSP release pinned to Android 17 QPR2 (`android17-qpr2-release`, SDK 37.2).
- [x] Modern 64-bit Goldfish base selected: `sdk_phone64_x86_64` / `emulator64_x86_64`.
- [x] Host preflight, full-source sync/build script and image packaging scripts added.
- [x] Static CI checks validate LYRO overlays against the pinned platform resources and verify the Goldfish base-product configuration. The integration script checks the exact Goldfish device files inside the synced AOSP tree.
- [ ] Run a full AOSP product graph check (`m nothing`) on a suitably provisioned Linux host.
- [ ] Complete the first full LYRO AOSP build and boot the resulting image.
- [ ] Publish a verified emulator image package as a GitHub Release.
- [ ] Select and separately validate a physical-device target.

> **Current reality:** the repository contains LYRO's product layer and the build/release tooling. It does not yet contain a complete AOSP source checkout or a bootable LYRO system image. The standalone Home APK is only one part of the system.

## Why the whole AOSP source is not stored here

AOSP is a multi-repository source tree managed by Google's `repo` tool. LYRO keeps its own product code in this repository and downloads the exact pinned AOSP revision into a separate build workspace. This is how large AOSP-derived projects avoid copying the entire platform source into each product repository.

The selected AOSP foundation is the modern Goldfish 64-bit emulator product:
- AOSP base product: `device/generic/goldfish/64bitonly/product/sdk_phone64_x86_64.mk`
- Board/device: `emulator64_x86_64`
- LYRO product: `lyro_x86_64-userdebug`

The previous legacy `sdk_phone_x86_64.mk` target is not used.

## Build a complete LYRO image

A complete build requires a **Linux x86_64** machine. The documented AOSP planning requirement is about **64 GiB RAM and 400 GiB free disk before syncing the source**. This project's preflight also requires at least 150 GiB free after the checkout, for generated build output. A normal free GitHub-hosted runner or the current small Codespace is not enough.

Install Google's `repo` launcher on the build machine, clone this LYRO repository, then run:

```bash
bash tools/check-aosp-build-host.sh /path/to/aosp-workspace --before-sync
AOSP_ROOT=/path/to/aosp-workspace \
  AOSP_SYNC_JOBS=4 AOSP_BUILD_JOBS=8 \
  bash tools/build-lyro-aosp.sh
```

The build script:
1. Checks the host before syncing.
2. Initializes or verifies the pinned Android 17 QPR2 manifest.
3. Downloads the full source using `repo sync`.
4. Integrates the LYRO product and checks the Goldfish device tree.
5. Builds `lyro_x86_64-userdebug`.
6. Packages the emulator images, manifest lock and checksums under `dist/`.

For a detailed walkthrough, see [Building LYRO](build/BUILDING-LYRO.md).

## Downloadable releases

- **[Open the official LYRO downloads page](https://findlyservice-byte.github.io/lyro-os/download.html)** (available after GitHub Pages is enabled).
- **[View GitHub Releases](https://github.com/findlyservice-byte/lyro-os/releases)** for actual published build assets.

The intended release format is a **GitHub Release** containing the emulator image ZIP plus SHA-256 checksum files. The downloads page checks GitHub Releases directly and only displays image links once a real AOSP image package has been published. Until then it explicitly reports that the first full image is not available.

The package includes:
- The image partitions produced by AOSP and emulator boot files.
- The exact resolved AOSP manifest (`manifest-lock.xml`).
- Build metadata and instructions to run the image in Android Emulator.
- SHA-256 checksums for verification.

GitHub limits individual release assets to less than 2 GiB. If the image archive is larger, the packaging script splits it into numbered chunks. The chunks must be reassembled into the original ZIP before extracting it.

The release workflow is manual and targets a self-hosted Linux x64 build runner labelled `lyro-aosp-builder`. That runner must be attached to this repository and meet the AOSP resource requirements. **No build runner is currently bundled or provided by this repository**, so no complete OS download is published yet.

All first images are development/test `userdebug` emulator builds. They are **not production-signed, not intended for daily use, and not flashable to a physical phone**.

## Interactive preview

The browser-based design preview is in [`preview/index.html`](preview/index.html). Its GitHub Pages workflow is ready, but the repository currently has no Pages site enabled. To publish it, open **Settings → Pages** and set **Source** to **GitHub Actions** once.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Build plan](docs/BUILD-PLAN.md)
- [Full AOSP build instructions](build/BUILDING-LYRO.md)

## Principles

1. A bootable operating system, not an app-only launcher.
2. AOSP foundation with LYRO-owned product configuration and original UX.
3. Emulator-first development; physical hardware only after a compatible target is selected.
4. No fake integrations or functionality claims without implementation and tests.
