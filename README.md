# LYRO OS

**LYRO OS** is an independent mobile operating-system project built on the Android Open Source Project (AOSP), with an original interface and product identity.

The first milestone is a bootable x86_64 virtual-device build. Physical-device support comes later, after selecting a supported phone and its required device/vendor components.

## Project status

- [x] Clean project repository created.
- [ ] Build environment inspected.
- [ ] AOSP release and manifest pinned.
- [ ] First LYRO product configuration integrated.
- [ ] First virtual-device image built and booted.
- [ ] LYRO interface and system apps implemented.
- [ ] Physical-device port selected and validated.

> This repository is the LYRO product layer and project tooling. It is not a copy of the full AOSP source tree. AOSP source will be synced separately in the build workspace.

## First milestone

Validate the Codespace host (Linux version, CPU, RAM, free disk and required tools) before downloading AOSP. A full AOSP checkout/build is large and may exceed the storage or memory available in a standard Codespace.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Build plan](docs/BUILD-PLAN.md)

## Principles

1. A real bootable operating system, not a launcher presented as an OS.
2. AOSP foundation, with LYRO-owned product configuration and original UX.
3. Emulator-first development; physical hardware only after a compatible target is chosen.
4. No fake integrations or claims of functionality before implementation and testing.
