# LYRO OS — Experience specification

Status: partially implemented. LYRO Home, first-run Setup, branded Settings, Android overlays and boot artwork are present in the source tree. The full ROM has not been built, and several system surfaces remain planned rather than implemented.

## Product principles

- **Own identity:** LYRO OS has its own visual language, names, icons, sounds and interaction patterns.
- **Clarity first:** important actions are easy to find; avoid decorative clutter.
- **Consistent motion:** transitions should communicate state changes and remain smooth on supported hardware.
- **Privacy by default:** permissions are understandable, visible and controllable.
- **Accessible:** readable contrast, scalable text, clear focus states, reduced-motion support and controls that match the actual device hardware.
- **Honest system UI:** system status, battery, network, permissions and errors must reflect real device state.

## First target

The first physical-device candidate is the Samsung Galaxy Grand Prime SM-G530MU on LineageOS 14.1 / Android 7.1.2. Its legacy navigation must respect the handset's physical Home and capacitive navigation keys. Modern edge/back gestures are a separate future feature and must not be shown as available on Android 7 unless implemented and tested.

## Main system surfaces

1. **Boot experience — partially implemented:** LYRO wordmark animation and device-sized assets; recovery-state branding remains planned.
2. **Lock screen — platform-based:** the legacy Android lock screen remains the LineageOS implementation with LYRO wallpaper and SystemUI colour overlays.
3. **Home — implemented in source:** native LYRO launcher, searchable app grid, clock/date and Settings entry point.
4. **Quick controls — platform-based:** Android SystemUI owns the real Wi-Fi, mobile, Bluetooth, flashlight, rotation, airplane and battery controls; LYRO supplies a device-appropriate tile order.
5. **Notifications — platform-based:** LineageOS SystemUI remains the real notification implementation; deeper LYRO customisation remains planned.
6. **Settings — partially implemented:** searchable LYRO hub opens real Android settings panels for connectivity, display, sound, notifications, apps, battery, location, accessibility, security and device information.
7. **Multitasking — platform-based:** Android's existing Recents implementation remains responsible for task switching.
8. **Setup flow — implemented in source:** three-step LYRO introduction, hardware-key guidance for the legacy phone and local completion fallback for standalone launcher testing.

## Visual direction

- Dark and light themes.
- Deep graphite and soft neutral surfaces, with a distinctive LYRO accent colour.
- Clear typography and generous spacing.
- Rounded geometry used consistently, not excessively.
- Subtle depth and motion; no imitation of another company's logos, assets or proprietary screens.

Exact colours, typography, icon grid and motion timings will be recorded in design tokens before implementation.

## Engineering boundaries

- The launcher is only one part of the experience; it does not make an app into an operating system.
- System bars, lock screen, notifications, permissions, settings and boot flow require platform-level integration.
- Every visual control must connect to a real Android framework or system service. No fake toggles or simulated system status.
- Changes must preserve AOSP licensing notices and upstream attribution.

## Acceptance checks for the first interface milestone

- Every screen has a defined purpose and navigation path.
- Light and dark themes remain legible.
- Essential controls have loading, unavailable and error states.
- Accessibility labels and focus navigation are defined.
- No screen uses placeholder controls that appear functional but do nothing.
