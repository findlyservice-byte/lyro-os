# LYRO OS build plan

## Milestone 0 — validate the build environment

**Tooling prepared.** The current Codespace has enough resources for the LYRO app/product layer and CI checks, but not a full AOSP source checkout and compile. The reusable preflight checks Linux x86_64, 64 GiB RAM, 400 GiB free before source sync and at least 150 GiB free after sync.

## Milestone 1 — mobile ARM64 GSI product

**Configuration prepared; full AOSP graph check pending.**

The project is pinned to Android 17 QPR2, branch `android17-qpr2-release`, SDK 37.2. LYRO now registers `lyro_gsi_arm64-userdebug`, inheriting AOSP's `gsi_arm64` base. The existing x86_64 emulator product remains secondary.

New mobile files:
- `build/aosp-gsi-source.env` — pinned mobile target.
- `vendor/lyro/products/lyro_gsi_arm64.mk` — GSI product definition.
- `tools/integrate-lyro-gsi.sh` — branch/product/overlay validation, integration and `m nothing` / full build.
- `tools/build-lyro-gsi.sh` — full source sync and GSI build.
- `tools/package-lyro-gsi.sh` — system partition package, source lock and checksums.
- `.github/workflows/lyro-aosp-image.yml` — manual mobile GSI build and prerelease publication.

## Milestone 2 — compile and package the mobile image

**Pending a qualified builder.**

Still required:
1. Sync the pinned full AOSP source tree.
2. Run `m nothing` for `lyro_gsi_arm64-userdebug`.
3. Fix any real Soong/product/overlay errors produced by that exact branch.
4. Build the GSI system image.
5. Inspect image contents and package checksums.
6. Publish only after the package passes integrity checks.

A suitable builder needs roughly 64 GiB RAM and 400 GiB free disk before initial sync. The workflow expects a self-hosted Linux x64 runner labelled `lyro-aosp-builder`; it has not executed a full GSI build yet.

## Milestone 3 — validate one real phone

**Not started. Exact model required.**

A GSI can run only on a compatible device. Before installation, confirm ARM64, full Project Treble support, original launch version/API, VNDK compatibility, partition layout, AVB and the manufacturer's recovery/install procedure. A generic ARM64 image is not universal firmware.

The first real-device test must verify boot, display, touch, Wi-Fi, Bluetooth, audio, telephony, cameras, sensors, charging and suspend/resume. Do not mark the phone supported until these checks pass.

## Milestone 4 — LYRO experience

**Product layer in progress.**

Implemented:
- Native first-run Setup.
- LYRO Home app with launcher role.
- Branded Settings hub and native settings intents.
- Color/resource overlays, default wallpaper, lock-screen wallpaper link and boot animation.
- Initial SystemUI/Quick Settings configuration.

Still required in a booted GSI and on physical hardware: lock screen polish, notification shade/Quick Settings, first-party apps and consistent interaction/animation behavior.

## Milestone 5 — release and updates

**Release tooling prepared; no mobile image published yet.**

The download page reads actual GitHub Release assets and will display the ARM64 GSI only after publication. The release includes the image, manifest lock, build metadata and SHA-256 checksums. GitHub Pages still requires the repository's Pages source to be set to GitHub Actions once.

No production signing, OTA system or physical-device compatibility is claimed.

## Principles

- The mobile GSI is the primary target; emulator images are secondary engineering aids.
- Do not claim a GSI boots on a phone before testing that exact model and variant.
- Do not label the Home APK or web preview as a complete OS.
