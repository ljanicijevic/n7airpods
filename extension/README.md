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
