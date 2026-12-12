# LYRO OS

**LYRO OS** is an independent mobile operating-system project built on the Android Open Source Project (AOSP), with an original interface and product identity.

The first target is a bootable x86_64 virtual device. Physical-device support comes later, after choosing one exact phone model and validating its device-specific components.

## Project status

- [x] Repository and LYRO product layer created.
- [x] Codespace build host inspected; it is too small for a full AOSP build.
- [x] AOSP release pinned to **Android 17 QPR2** (`android17-qpr2-release`, API 37.2).
- [x] Initial x86_64 product files, LYRO boot animation and wallpaper created.
- [x] Native LYRO first-run setup, home screen and branded Settings hub implemented.
- [x] Static Android/AOSP resource and Java compilation checks passing against the pinned Android 17 QPR2 branch.
- [x] Android API 35 emulator smoke test: first-run setup, LYRO Home, Settings button, and Back navigation all passed.
- [ ] Validate the product graph inside a full pinned AOSP checkout (`m nothing`).
- [ ] Build and boot the complete LYRO system image.
- [ ] Finish the full system experience and run device-level regression tests.
- [ ] Select and validate a physical-device port.

> **Important:** this repository contains LYRO's product layer and build tooling, not the complete AOSP source tree or a bootable system image. The standalone LYRO Home APK is only one system component; it is not LYRO OS.

## Build target

The pinned source and manifest branch are defined in [`build/aosp-source.env`](build/aosp-source.env). The integration script checks that the AOSP checkout matches this release before copying LYRO into it.

```bash
source build/aosp-source.env
repo init -u "$AOSP_MANIFEST_URL" -b "$AOSP_MANIFEST_BRANCH" --partial-clone -c
repo sync -c -j4
```

After syncing, integrate LYRO and validate the product graph:

```bash
AOSP_ROOT=/path/to/aosp bash tools/integrate-into-aosp.sh --check
```

A full image build is only appropriate on a Linux host with enough RAM and disk space. The current Codespace was measured at 4 logical CPUs, about 15 GiB RAM and roughly 12 GiB free workspace storage, so it cannot produce a complete AOSP image.

## Web preview

The interactive design preview is in [`preview/index.html`](preview/index.html). Its GitHub Pages workflow is ready, but the repository currently has no Pages site enabled. To publish it once, open **Settings → Pages** in this repository and set **Source** to **GitHub Actions**. The next workflow run can then deploy the preview automatically.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Build plan](docs/BUILD-PLAN.md)

## Principles

1. A real bootable operating system, not a launcher presented as an OS.
2. AOSP foundation, with LYRO-owned product configuration and original UX.
3. Emulator-first development; physical hardware only after a compatible target is chosen.
4. No fake integrations or claims of functionality before implementation and testing.
