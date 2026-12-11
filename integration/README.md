# integration/

The one change the app needs in [NanoApps](https://github.com/nfzerox/NanoApps). You normally do not touch this by
hand: `../install.sh` applies it. The Bluetooth side needs no change to NanoApps; it is a resident extension, see
[../extension/](../extension/README.md).

| File | What it is |
|---|---|
| `hb_lv_backbuf.patch` | `sdk/hb_lv_surface.c`: an opt-in (`HB_LV_BACKBUF`) cached back buffer and a fast RGB565 presenter for LVGL surface apps. Apps that do not define `HB_LV_BACKBUF` draw as before. |

What it is for is in [../docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md#making-the-page-fast). It only touches the
app side: the resident, `sdk/hb_shared.h` and every other file are left as they are.

## By hand

With a NanoApps checkout that has resident extensions (`sdk/hb_extension.h`):

```sh
cd NanoApps
git apply /path/to/n7airpods/integration/hb_lv_backbuf.patch
cp -R /path/to/n7airpods/app/aap_ctl apps/aap_ctl
cp /path/to/n7airpods/extension/hb_aap_shared.h apps/aap_ctl/
./start build aap_ctl
make -C /path/to/n7airpods/extension NANOAPPS="$PWD"
./start extension install /path/to/n7airpods/extension/build/Extensions/airpods.hbapp   # the iPod restarts
./start install aap_ctl
```

The app and the extension are a pair. If the app does not find the extension (an older NanoApps, the extension
not installed, or a different version of it) it shows "Update Needed" instead of guessing.
