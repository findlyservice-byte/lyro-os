# Building LYRO OS from AOSP

This guide builds the complete **LYRO x86_64 emulator system image** from the pinned Android 17 QPR2 source. It is separate from the standalone LYRO Home APK build.

## 1. What the successful builds mean

There are three different outputs in this project:

| Output | What it proves |
|---|---|
| `LyroHome-debug.apk` | LYRO Home, Setup and Settings compile as an Android app. |
| API 35 smoke test | The standalone app installs and its Setup/Home/Settings navigation works in an Android emulator. |
| Full AOSP image | The Android framework, kernel/emulator device configuration, product overlays and LYRO system app are built together into a bootable system image. |

Only the third is a complete LYRO OS emulator build. The first two do not replace it.

## 2. Why a suitably sized build machine is required

AOSP is a manifest-managed collection of hundreds of Git repositories. The entire source checkout and output tree are substantially larger than this project's own repository.

Before syncing, Google documents a planning budget around 64 GiB RAM and 400 GiB free disk space. After the checkout is present, this project reserves at least 150 GiB for generated build output. Linux x86_64 is the supported build host for this first target.

The normal free GitHub-hosted runner and the small Codespace used to develop LYRO do not meet that requirement. Do not start a full source sync on them; the preflight script deliberately rejects undersized hosts.

## 3. Pinned source and product

The pinned source config is `build/aosp-source.env`:

- Manifest: `https://android.googlesource.com/platform/manifest`
- Branch: `android17-qpr2-release`
- Release: Android 17 QPR2 / SDK 37.2
- Emulator base: `device/generic/goldfish/64bitonly/product/sdk_phone64_x86_64.mk`
- Goldfish device: `emulator64_x86_64`
- LYRO product: `lyro_x86_64-userdebug`

The old `sdk_phone_x86_64.mk` product is not used. The integration script checks that the current Goldfish product registry and device files are present in the checkout.

## 4. Host prerequisites

Use a dedicated Linux x86_64 build machine with:
- 64 GiB RAM or more.
- About 400 GiB free disk before syncing the source.
- At least 150 GiB free after the source has been synced.
- A suitable number of CPU threads (8 or more recommended).
- Git, Python 3, Java/build prerequisites required by AOSP, and Google's `repo` launcher.
- `zip` and `sha256sum` for packaging.
- GitHub CLI (`gh`) if you want the self-hosted workflow to publish a Release automatically.

Install host packages according to the official Android source setup documentation. The LYRO script does not install system packages or change the machine's OS.

## 5. Run the full build

Clone this LYRO repository on the build host, then run:

```bash
bash tools/check-aosp-build-host.sh /mnt/aosp/lyro-workspace --before-sync

AOSP_ROOT=/mnt/aosp/lyro-workspace \
AOSP_SYNC_JOBS=4 \
AOSP_BUILD_JOBS=8 \
LYRO_OUTPUT_DIR="$PWD/dist" \
bash tools/build-lyro-aosp.sh
```

The build script will:
1. Check the host before syncing.
2. Initialize the pinned manifest, or verify that an existing checkout uses the same branch.
3. Run `repo sync -c -j4`.
4. Check the post-sync disk budget.
5. Copy `vendor/lyro` into the AOSP tree and generate its boot animation and wallpaper.
6. Select `lyro_x86_64-userdebug` and verify that it resolves to `emulator64_x86_64`.
7. Run `m -j8`.
8. Package the emulator images and source manifest under `dist/`.

To check product configuration without compiling the full image, use an already synced AOSP tree:

```bash
AOSP_ROOT=/mnt/aosp/lyro-workspace bash tools/integrate-into-aosp.sh --check
```

## 6. Boot the resulting image

From a host that has the Android Emulator executable available:

```bash
AOSP_ROOT=/mnt/aosp/lyro-workspace bash tools/run-lyro-emulator.sh
```

The script verifies the resolved product device and required output images before starting the emulator. Then run the LYRO boot verifier against the running emulator:

```bash
bash tools/verify-lyro-boot.sh
```

A successful build command alone is not enough. Mark the OS boot milestone complete only after the actual image reaches Android's boot-complete state and the LYRO Setup/Home checks pass.

## 7. Publish the downloadable image

The packager creates:
- `LYRO-OS-Android-17-QPR2-x86_64-userdebug.zip`
- A SHA-256 checksum file.
- A source `manifest-lock.xml`.
- Instructions and build metadata inside the ZIP.

GitHub Release assets must individually be below 2 GiB. If the ZIP is too large, the packaging script splits it into 1.8 GiB chunks and writes part checksums. Reassemble all chunks in numerical order before checking the ZIP checksum and extracting it.

The workflow `.github/workflows/lyro-aosp-image.yml` is manual and targets a self-hosted runner with labels:

`self-hosted`, `linux`, `x64`, `lyro-aosp-builder`.

This lets a maintainer attach a suitably sized build machine without putting the entire AOSP source tree into this repository or paying for a GitHub-hosted larger runner. A suitable runner has not yet executed this workflow. Until a machine with these resources is attached and a full build/boot test succeeds, there is no full LYRO OS image download to offer.

## 8. What the first image is — and is not

The first package is a `userdebug` emulator development image. It is for running in the Android Emulator, investigating integration issues and developing the LYRO system experience.

It is not production-signed, it is not an OTA update, and it is not an installer or flashable image for a physical phone. A phone port requires a specific supported model, matching device tree, kernel and hardware-specific components, plus separate testing and signing.
