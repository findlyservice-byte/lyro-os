# Building LYRO OS — Mobile ARM64 GSI

This guide builds LYRO's **Android 17 QPR2 ARM64 Generic System Image (GSI)**. The x86_64 emulator product remains a separate secondary development target.

## 1. What the mobile GSI is

The GSI uses AOSP's `gsi_arm64` base product and adds LYRO's product configuration, Home/Setup/Settings package, overlays, boot animation and build properties.

A GSI is a generic Android system image, not a complete firmware image for every phone. The package replaces the generic system partition(s) while the phone retains its own device-specific bootloader, kernel, vendor implementation, modem firmware and recovery.

## 2. Device compatibility

Before considering installation on a phone, its exact model and regional variant must be checked. Google's baseline GSI requirements are:

- ARM64 architecture.
- Full Project Treble compliance.
- Originally launched with Android 9 / API 28 or newer.
- Bootloader unlock support and an unlocked state.
- Compatible VNDK level, partition layout and AVB configuration.

The manufacturer-specific install procedure must be followed. A mismatched GSI can prevent the phone from booting; installation can erase data and affect warranty. Keep the original manufacturer firmware and a recovery path. The first LYRO build is development/test only, not production-signed or CTS-certified.

References: [GSI overview](https://developer.android.com/topic/generic-system-image), [GSI release page](https://developer.android.com/topic/generic-system-image/releases).

## 3. Pinned AOSP product

The mobile configuration is `build/aosp-gsi-source.env`:

- Manifest: `https://android.googlesource.com/platform/manifest`
- Branch: `android17-qpr2-release`
- Release: Android 17 QPR2 / SDK 37.2
- AOSP base product: `gsi_arm64`
- LYRO product: `lyro_gsi_arm64`
- Device: `gsi_arm64`
- Variant: `userdebug`

The source product is defined by AOSP in `gsi_arm64.mk`; LYRO inherits it rather than inventing a phone-specific board or kernel.

## 4. Build host

Use a dedicated Linux x86_64 build machine with:

- 64 GiB RAM or more.
- About 400 GiB free disk before the first source sync.
- At least 150 GiB free disk after source sync for build output.
- 8 or more CPU threads recommended.
- Git, Python 3, Java and the host prerequisites documented by AOSP.
- Google's `repo` launcher.
- `zip`, `sha256sum`, and GitHub CLI (`gh`) for automated publishing.

The free GitHub-hosted runner and the small Codespace used for LYRO's app work do not meet the full AOSP resource requirement. The scripts intentionally stop before syncing/building on an undersized host.

## 5. Run the mobile build

Clone this repository on the qualified build host, then run:

```bash
bash tools/check-aosp-build-host.sh /mnt/aosp/lyro-workspace --before-sync

AOSP_ROOT=/mnt/aosp/lyro-workspace \
AOSP_SYNC_JOBS=4 \
AOSP_BUILD_JOBS=8 \
LYRO_OUTPUT_DIR="$PWD/dist" \
bash tools/build-lyro-gsi.sh
```

The script initializes or verifies the pinned manifest, runs `repo sync`, integrates the LYRO product, checks that `lunch lyro_gsi_arm64-userdebug` resolves to device `gsi_arm64`, runs `m -jN` and packages the resulting system image.

For a product-graph check without a full compile, use a previously synced checkout:

```bash
AOSP_ROOT=/mnt/aosp/lyro-workspace bash tools/integrate-lyro-gsi.sh --check
```

This runs AOSP's `m nothing`. It is still an unverified milestone until executed on the pinned full source tree.

## 6. Package and release

The packager creates:

- `LYRO-OS-Android-17-QPR2-GSI-ARM64-userdebug.zip`
- `system.img` and optional `system_ext.img` / `product.img`, when produced by AOSP.
- `manifest-lock.xml` with the exact resolved source revisions.
- Build metadata and SHA-256 checksums.

Large ZIPs are split into numbered parts below GitHub's per-asset size limit. Download every part and reassemble in numerical order before verifying the original ZIP checksum.

The manual workflow is `.github/workflows/lyro-aosp-image.yml` and uses a self-hosted runner labelled `lyro-aosp-builder`. The runner must have the resources and prerequisites above.

## 7. Physical-device validation

A successful AOSP compile is not proof that a GSI boots on a particular phone. The first real-device milestone must use a named model and regional variant, confirm GSI/VNDK/partition compatibility, boot the system and test core hardware functions.

No universal flashing script is provided. Do not try to install the image on an unknown device. The device-specific route can be prepared only after its exact model and variant are identified and validated.

## 8. Secondary emulator target

The previous x86_64 Goldfish build remains available for internal interface/product development:

```bash
AOSP_ROOT=/mnt/aosp/lyro-workspace bash tools/build-lyro-aosp.sh
```

That image is for Android Emulator only and is not the mobile release.
