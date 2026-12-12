# LYRO OS build plan

## Milestone 0 — validate the build host

**Completed for the development environment.** The Codespace inspected earlier has Linux x86_64, 4 logical CPUs, about 15 GiB RAM and roughly 12 GiB free workspace storage. It can edit LYRO and build/test the standalone app layer, but it cannot sync or compile the complete AOSP platform.

The full AOSP build path now has a reusable preflight script. It checks Linux x86_64, at least 64 GiB RAM, 400 GiB free before source sync and at least 150 GiB free after sync.

## Milestone 1 — pin AOSP and select the correct emulator product

**Completed in the repository.**

The source is pinned to Android 17 QPR2, branch `android17-qpr2-release`, SDK 37.2. The earlier product base `sdk_phone_x86_64.mk` was removed upstream. LYRO now inherits the modern Goldfish 64-bit product `device/generic/goldfish/64bitonly/product/sdk_phone64_x86_64.mk`, with device `emulator64_x86_64`.

The integration script checks the AOSP Goldfish product registry and device tree before copying the LYRO layer or entering the build.

## Milestone 2 — build and boot the full emulator system

**Tooling prepared; complete build not yet run.**

The repository now has:
- `tools/check-aosp-build-host.sh` — refuses to start on an undersized machine.
- `tools/build-lyro-aosp.sh` — initializes/verifies the pinned repo manifest, syncs all AOSP projects, integrates LYRO, builds and calls the packager.
- `tools/integrate-into-aosp.sh` — validates the modern Goldfish base, selects LYRO and runs `m nothing` or `m -jN`.
- `tools/run-lyro-emulator.sh` — selects the configured target and starts a locally built emulator image.
- `tools/package-lyro-image.sh` — gathers partition images and boot files, records the exact source manifest and creates checksums.

Still required on a qualified Linux build host:
1. Run the full source sync.
2. Resolve any AOSP Soong/product/overlay errors produced by the real Android 17 QPR2 build graph.
3. Complete the LYRO userdebug image build.
4. Boot it with Android Emulator and run the LYRO boot verifier.
5. Only then publish the first emulator release.

The successful API 35 app smoke tests in GitHub Actions prove the LYRO app layer; they do not prove that the complete Android 17 QPR2 image builds or boots.

## Milestone 3 — LYRO experience

**In progress.** Implemented in the product layer:
- Native first-run setup flow.
- LYRO home screen with clock, date, app discovery, search and launch.
- Branded Settings hub with functional Android settings intents and native line icons.
- LYRO color/resource overlays, boot animation, default wallpaper and lock-screen wallpaper link.
- Initial SystemUI color and Quick Settings tile-order overlays.
- Gesture-navigation defaults.

Still to build and validate in the complete AOSP image: deeper lock-screen customization, notification shade and Quick Settings polish, first-party apps and consistent interaction/animation behavior.

## Milestone 4 — test and publish a downloadable image

**Release pipeline prepared; waiting for a build machine.**

The intended release is a prerelease GitHub Release containing:
- x86_64 emulator image ZIP.
- Exact AOSP `manifest-lock.xml`.
- Build metadata and run instructions.
- SHA-256 checksums.

The packager splits an image archive that exceeds the GitHub per-asset size limit into parts below 2 GiB. It also retains checksums so the downloaded package can be verified after reassembly.

The workflow is manual and targets a self-hosted runner labelled `lyro-aosp-builder`. This runner must be Linux x64 and have the AOSP disk/RAM requirements. It is not currently configured or included in the repository. A standard GitHub-hosted runner is not sufficient for this full build.

Images are development/test `userdebug` emulator images, not production-signed physical-device packages.

## Milestone 5 — physical-device port

Not started. Select one supported phone only after checking its exact model and variant, bootloader unlock policy, kernel source, device tree and required vendor components. No physical-device compatibility is claimed.

## Web preview

The interactive design preview is `preview/index.html`. The Pages workflow is validated, but the repository does not yet have a GitHub Pages site enabled. Configure **Settings → Pages → Source: GitHub Actions** once in the repository.

## Principles

- Do not claim a full OS image until AOSP compiles and the image boots.
- Do not label an emulator image as a phone installer.
- Keep the exact AOSP manifest for reproducibility.
