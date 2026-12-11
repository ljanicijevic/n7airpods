# extension/

The AirPods resident extension: the Bluetooth side of n7airpods, built as one image, `airpods.hbapp`, that
NanoApps' resident loads from `/Library/Extensions/` once per boot (see `sdk/hb_extension.h` in NanoApps). It runs
in the resident's context for the rest of the boot, which is what the AAP channel needs
([../docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md#why-the-resident-owns-bluetooth)).

```sh
make NANOAPPS=/path/to/NanoApps      # build/airpods.hbapp, and the install-ready build/Extensions/airpods.hbapp
```

| File | What it is |
|---|---|
| `airpods.c` | the entry: sets up the state, installs the flight recorder and the Device-ID hook, returns the descriptor (id `'AAP2'`, `poll`, `state`) |
| `airpods.h` | what the modules call in each other |
| `hb_aap_shared.h` | the state block the app reads (`hb_aap_state_t`), with a magic, an ABI number and a size; the app builds with the same header |
| `aap_transport.c` | owns the AAP L2CAP channel; decodes notifications; takes the app's intents |
| `aap_le.c` | BLE advertisement parser and scan control |
| `aes128.c`, `aes128.h` | AES-128 decryption for the advertisements' exact levels |
| `btlog.c` | Bluetooth flight recorder (observation only; `/Apps/Data/btlog.off` turns it off) |
| `did_spoof.c` | Device-ID record experiment (off unless `/Apps/Data/did.on` exists) |

The code depends on addresses in firmware 1.1.2, the only one NanoApps supports. The two hooks (the flight
recorder and the Device-ID record) check the stock bytes first and change nothing if they do not match.

## When it runs

NanoApps' resident calls the entry once per boot, in its first Home action and after its own firmware fixes. The
entry sets up the transport state, installs the flight recorder and then the Device-ID hook, and returns the
descriptor. From then on the resident calls `poll` on every Home action, after its own Bluetooth upkeep; while the
app is in the foreground, Home actions stop and the app calls the same function itself. In `./start trace` the
entry's `BTLOG` and `DIFIX` lines come first, then NanoApps' `EXTREG` with `0x32504141` (`'AAP2'`).

## What it changes in firmware

NanoApps has no hook chaining: an extension may only patch firmware functions that the resident, and any extension
loaded before it, left stock. These are the only firmware places this extension changes, all by the flight recorder
(`btlog.c`) and the Device-ID hook (`did_spoof.c`). On firmware 1.1.2, NanoApps' resident patches none of them.

| Address | What | Change |
|---|---|---|
| `0x087eaa5c` | the Bluetooth logger's method slot (its vtable `0x087eaa54` + 8) | points at the recorder's wrapper, which records and then jumps to the stock method `0x082bff0d` |
| `0x08438f18` | the LE advertisement handler | 8-byte jump to the recorder's tap |
| `0x0843aa00` | `LeCentral::startScan` | 8-byte jump to the recorder's tap |
| `0x0843aef8` | `LeCentral::stopScan` | 8-byte jump to the recorder's tap |
| `0x080245a4` | `registerApplicationSession` | 8-byte jump to the recorder's tap |
| `0x080f34c0` | `OI_DI_Register` (the Device-ID record) | 8-byte jump to the Device-ID hook |

The AAP transport (`aap_transport.c`) and the LE scan control (`aap_le.c`) only call firmware functions and keep
their state in the extension's own memory. Each hook accepts the stock bytes, or the jump a previous boot left in
memory that survived a warm restart, and builds its trampoline from the stock bytes either way. That check cannot
tell a previous boot's jump from one another extension made in this boot, so an extension that hooks one of these
places and loads first (its name sorts before `airpods.hbapp`) would lose its hook.
