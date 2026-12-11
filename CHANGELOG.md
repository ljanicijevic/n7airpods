# Changelog

## 0.2.0 - unreleased: a NanoApps resident extension

- The Bluetooth side (the AAP channel, the LE listener, the flight recorder, the Device-ID hook) is now a NanoApps
  resident extension, `/Library/Extensions/airpods.hbapp`, built from `extension/`. n7airpods no longer patches
  or replaces NanoApps' resident, and no longer changes `sdk/hb_shared.h`.
- Needs a NanoApps with resident extensions (`sdk/hb_extension.h`); `install.sh` refuses a checkout without them
  and no longer pins a NanoApps commit. The one remaining patch is app-side (`integration/hb_lv_backbuf.patch`).
- The app finds the extension's state with `hb_extension_find` and keeps its magic, ABI and size checks. Without
  the extension it shows **Update Needed**.
- `install.sh` builds the extension and the app and installs both; `--remove` removes the extension.
  `--restore-stock` is gone.
- NanoApps loads the extension in the resident's first Home dispatch, where the patched resident installed the
  flight recorder and the Device-ID hook; the AAP state, which it set up at its own start, is now set up there too.
  The six firmware places the extension hooks are listed in `extension/README.md`; NanoApps' resident patches
  none of them.
- The flight recorder's block address still goes in the boot report, so `tools/btlog.py` works as before.
- Built and unit-tested; not yet run on a device.

## 0.1.1 - NanoApps 1.1.4

- Moved to NanoApps 1.1.4 (`40e92c8`). The 0.1.0 installer pinned NanoApps 1.0.1, so on an iPod already running
  a newer NanoApps it replaced the resident with an older one and lost what 1.1.x added (iOS app support,
  Lightning EarPods, the H2 AirPods Bluetooth fix, status-bar icons). `--restore-stock` now restores the 1.1.4
  resident as well. The patch makes the same five changes; only its context moved.

## 0.1.0 - first public release

- AirPods page for the iPod nano 7G (NanoApps app `aap_ctl`): battery for left bud, right bud and case with
  charging state; name, model, serial and firmware; listening mode (Off, Transparency, Adaptive, Noise
  Cancellation, per model); Conversation Awareness and Noise Cancellation with One AirPod.
- Case battery and lid state from BLE advertisements, exact levels with the AirPods' proximity key.
- Resident modules for NanoApps: the AAP L2CAP channel, the LE listener, a Bluetooth flight recorder.
- iOS-style UI with the Inter typeface, 60-fps-class scrolling (cached page, direct RGB565 present), animated
  selection and switches, press feedback.
- `install.sh` builds everything from source against a pinned NanoApps commit and installs it;
  `--build-only`, `--no-apple-art` and `--restore-stock` options.
- Tested on an iPod nano 7G (A1446), firmware 1.1.2, with AirPods Pro 2 (USB-C). Other models are in the capability
  table but unverified.
