<p align="center">
  <img src="docs/images/hero.jpg" width="760" alt="An iPod nano 7th generation showing the AirPods page, next to AirPods Pro 2 in their open case">
</p>

# n7airpods

**AirPods controls for the iPod nano 7th generation.** Battery for each bud and the case, listening modes,
Conversation Awareness and more, in an iOS-style page on a 2012 iPod nano.

![license MIT](https://img.shields.io/badge/license-MIT-blue)
![iPod nano 7G](https://img.shields.io/badge/iPod%20nano-7th%20gen%20%C2%B7%20fw%201.1.2-lightgrey)
![status experimental](https://img.shields.io/badge/status-experimental-orange)

It is an app for [NanoApps](https://github.com/nfzerox/NanoApps), plus a NanoApps resident extension that speaks
Apple's AirPods control protocol (AAP) over the nano's own Bluetooth. Nothing runs on the AirPods and nothing is needed
from an iPhone.

> **Experimental.** This patches the nano's Bluetooth handling at run time, from code that runs with the
> privileges of NanoApps' resident. It has been tested on one iPod nano and one pair of AirPods, and during
> development it crashed the nano more than once before the design settled. Read [Install](#install) before you start. This project is not affiliated with Apple.

## What it does

<p align="center"><img src="docs/screenshots/page.png" width="420" alt="The AirPods page: batteries, noise control, settings, about"></p>

- **Battery** for the left bud, the right bud and the case, with charging bolts. The case level comes from the
  AirPods' Bluetooth advertisements; the last known level is dimmed when it is stale.
- **Noise control**: Off, Transparency, Adaptive and Noise Cancellation, for the models that have them. The page
  follows changes made on the buds too (a stem squeeze moves the highlight).
- **Settings**: Conversation Awareness and Noise Cancellation with One AirPod, for the models that have them.
- **About**: model, serial number and firmware, read from the AirPods.
- **Only what your AirPods can do**: the page shows the rows the connected model supports, with the right
  pictures for each generation.
- **Feels native**: Inter typeface, iOS-dark colours, animated selection and switches, and scrolling at roughly
  50-60 fps (details in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#making-the-page-fast)).

<details>
<summary>More screenshots (other models, states)</summary>

<img src="docs/screenshots/models.png" alt="AirPods Pro, AirPods 4, AirPods 3 and AirPods Max pages">
<br><br>
<img src="docs/screenshots/states.png" width="520" alt="The empty and connecting states">

These are renders of the real page code with mock data (`tools/ui_preview`), not photos.
</details>

## Compatibility

| | |
|---|---|
| iPod | iPod nano 7th generation, firmware 1.1.2, running a [NanoApps](https://github.com/nfzerox/NanoApps) with resident extensions |
| Computer for the install | macOS (tested) or Linux (whatever NanoApps' own installer supports) |
| AirPods, **tested** | AirPods Pro 2 (USB-C), AirPods Pro 3 (A3064) |
| AirPods, supported on paper | AirPods 1, 2, 3, 4 (and 4 with ANC), Pro, Pro 2, Max, Max (USB-C) |

"On paper" means the page knows what each model can do (from published protocol documentation) but I have only
been able to try one. The page is built to fall back to the basics (batteries) for anything it does not
recognise, rather than offer controls that might not exist. If you try another model, please open an issue and
say how it went.

## Install

You need an iPod nano 7G that already runs NanoApps (follow
[its README](https://github.com/nfzerox/NanoApps#download-and-install-nanoapps) first), and AirPods paired with the
nano in its Bluetooth settings. The NanoApps on the iPod, and the checkout `install.sh` builds against, must be
one that loads **resident extensions** (it has `sdk/hb_extension.h`): the Bluetooth side of this project is one.
Older NanoApps releases do not, and `install.sh` refuses a checkout without them.

```sh
git clone https://github.com/danfragoso/n7airpods.git
cd n7airpods
./install.sh --build-only     # optional first run: builds everything, writes nothing to the iPod
./install.sh                  # builds, then installs the extension (the iPod restarts), then the app
```

`install.sh` gets NanoApps (or uses the checkout you give it with `--nanoapps DIR`), applies
[a small app-side patch](integration/hb_lv_backbuf.patch), adds the app, and builds it with NanoApps' own `./start`.
It builds the AirPods extension (`extension/`) against the same checkout. The first run is slow: NanoApps installs
missing build tools and compiles LVGL from scratch. Keep the iPod connected by USB until it says **Done**, then
unplug it.

What it changes on the iPod: it adds `Library/Extensions/airpods.hbapp` (NanoApps' resident loads it once per boot,
at the first Home screen action) and `Apps/AirPods.nanoapp`, and NanoApps deletes its guard file
`Library/Extensions/starting` if a failed start left one. NanoApps' own resident is not changed.

Options: `--nanoapps DIR` (use another NanoApps checkout), `--no-apple-art` (leave out Apple's pictures, see
[docs/ASSETS.md](docs/ASSETS.md)), `--yes` (do not ask before writing to the iPod).

Coming from 0.1.x: those versions replaced NanoApps' resident with a patched one. Installing a NanoApps with
resident extensions puts its own resident back; then run `./install.sh`. Delete an old `.nanoapps` folder first:
it is pinned to NanoApps 1.1.4 and carries the old patch.

### Prebuilt files

Releases up to 0.1.1 have `n7airpods-<version>-prebuilt.zip` with `Apps/AirPods.nanoapp` and a patched
`Library/resident.hbapp`, for the NanoApps they were made against. This version has no resident to ship: its files
are `Apps/AirPods.nanoapp` and `Library/Extensions/airpods.hbapp`, the latter in the checked slot format NanoApps'
resident loads. **`install.sh` is the tested way to install.**

### Updating and removing

- **Update**: `git pull`, then `./install.sh` again.
- **Remove the extension**: `./install.sh --remove` (NanoApps removes `/Library/Extensions/airpods.hbapp` and
  restarts the iPod). The AirPods app then shows **Update Needed** until you install it again.
- **Remove the app**: delete `Apps/AirPods.nanoapp` from the iPod's disk.
- NanoApps can also skip every extension for a while: while a file named `disabled` exists in
  `/Library/Extensions/` on the iPod, its resident loads none of them. It also skips them after a start that did
  not finish, until `/Library/Extensions/starting` is deleted (installing or removing any extension deletes it).
  The README of a NanoApps with extensions describes both files under **Resident extensions**.

## Using it

1. Pair your AirPods with the nano (Settings, Bluetooth) and connect them as you would for music.
2. Open **AirPods** on the Home screen.
3. After a moment the page appears. Tap a noise-control mode; flip a switch; scroll down for About.

If the AirPods are not connected the page says **Connect Your AirPods**. If the link is up but the control channel
is not, it says **Connecting...** and offers **Try Again**. If the AirPods extension is not running it says
**Update Needed**.

Plugging the nano into a computer switches its Bluetooth off (it enters disk mode), so the AirPods disconnect.
Unplug, and they reconnect.

## Troubleshooting

| What you see | What to do |
|---|---|
| "Connect Your AirPods" although they are connected | The page needs the normal audio link first. Check Bluetooth settings, put the AirPods in and reconnect, then tap **Try Again**. |
| "Connecting..." does not go away | Tap **Try Again**. After three failed attempts the extension waits until the link changes or you retry. Taking the AirPods out and in again, or reconnecting, restarts it. |
| "Update Needed" | The AirPods extension is not running. If the NanoApps on the iPod is older than resident extensions (every iPod set up with 0.1.x is), update NanoApps first, then run `./install.sh`. Otherwise run `./install.sh` again, against the NanoApps the iPod runs: it reinstalls the extension and deletes `/Library/Extensions/starting`, which a start that did not finish leaves behind and which stops every extension from loading. If it still shows, check that `/Library/Extensions/disabled` does not exist and that `airpods.hbapp` is among the first four extensions by name (NanoApps loads no more), then run `./start trace`: `EXTREG` with `0x32504141` means the extension loaded; `EXTSKIP` means NanoApps refused the file (for example one built against another NanoApps); `EXTOFF` and `EXTGUARD` mean the `disabled` or `starting` file stopped loading. |
| A switch snaps back with "Could not reach the AirPods" | The change could not be sent. Wait for the connection and try again. |
| The switches do not reflect a change you made on your iPhone | The AirPods only announce their settings when they connect; nothing tells the nano about later changes. Reconnect to refresh. |
| Case battery is dimmed or shows "-" | The case only advertises while its lid is open or it is charging; the page keeps the last level it saw. |
| `install.sh`: "no iPod found" | Connect the iPod, wake it, and use a direct USB port. For "Input/output error" see NanoApps' README (`./start fsck`). |
| Something else | Read the device's log: in `.nanoapps`, run `./start trace 200`. The Bluetooth flight recorder is read with `python3 tools/btlog.py` (see [tools/README.md](tools/README.md)). Open an issue with what you see. |

For debugging, the extension looks for two optional marker files at the path `/Apps/Data/` on the iPod:
`btlog.off` turns the Bluetooth flight recorder off, and `did.on` turns on a Device-ID experiment that is off by
default ([docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#safety-rules-the-code-follows)). I have not exercised either
switch on a device.

## Build, test, hack

```sh
./install.sh --build-only          # NanoApps checkout in .nanoapps, app + extension built
make -C extension NANOAPPS=DIR     # the extension alone, against any NanoApps checkout with extensions
tools/run_host_tests.sh            # AES and BLE parser unit tests, no iPod needed
tools/ui_preview/                  # render the page on the desktop (see tools/README.md)
```

| Folder | |
|---|---|
| `app/aap_ctl/` | the app: the page (`aap_ui.c`), the model table, generated icons, fonts and pictures |
| `extension/` | the AirPods resident extension: the Bluetooth side ([README](extension/README.md)) |
| `integration/` | the app-side NanoApps patch ([README](integration/README.md)) |
| `docs/` | [how it works](docs/ARCHITECTURE.md), [the AAP protocol notes](docs/PROTOCOL.md), [artwork](docs/ASSETS.md), and the [research log](docs/research/README.md) |
| `tools/` | tests, the desktop preview, asset generators, the flight-recorder reader |
| `research/` | the reverse-engineering phase: firmware scripts and early probes. Historical, and some of it crashed the iPod |

## Ideas

Not promises, in the order I would do them: an Adaptive noise level slider; live in-ear status for each bud;
more settings (Personalized Volume, volume swipe, tone volume, press speed and hold duration, sleep detection);
pausing music when a bud comes out. Not planned: renaming the AirPods and the hearing-aid features, which need
an enrollment from an iPhone.

## Credits

- [NanoApps](https://github.com/nfzerox/NanoApps) by nfzerox and contributors: the platform that makes this
  possible. Its own thanks go to nano7-untethered, andrew867's NanoApps, NanoBtFix (Merquice), nano7-a1717-dock,
  nano7kit (Shimku) and ipod_sun (ninjaprawn); NanoBtFix's work on this device's Bluetooth was the foundation.
- [LibrePods](https://github.com/kavishdevar/librepods) by kavishdevar: its documentation of the AirPods protocol
  made this possible. No code was copied.
- [blueth4w](https://github.com/kilo2071/blueth4w) (kilo2071) showed the nano's Bluetooth stack could be understood;
  [wInd3x](https://github.com/freemyipod/wInd3x) (freemyipod) made the firmware readable.
- [Inter](https://github.com/rsms/inter) typeface, [LVGL](https://github.com/lvgl/lvgl).

## License

MIT, see [LICENSE](LICENSE). Apple's artwork and third-party components have their own terms, see
[NOTICE.md](NOTICE.md). Apple, AirPods and iPod are trademarks of Apple Inc.
