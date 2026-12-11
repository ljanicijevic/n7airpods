#!/usr/bin/env bash
# install.sh - add the AirPods app to an iPod nano 7G that runs NanoApps.
#
#   ./install.sh                 build everything from source and install it on the connected iPod nano
#   ./install.sh --build-only    build only; touch nothing on the iPod (a good first run)
#   ./install.sh --remove        remove the AirPods extension from the iPod
#
# It needs a NanoApps with resident extensions (sdk/hb_extension.h). NanoApps' own resident stays as it is.
# What it does, in order:
#   1. gets NanoApps (github.com/nfzerox/NanoApps), or uses the checkout given with --nanoapps
#   2. applies integration/hb_lv_backbuf.patch (an app-side rendering option) and adds the app (app/aap_ctl)
#      to that checkout
#   3. builds the app with NanoApps' own ./start (which installs missing compilers and tools itself, the
#      first run takes a few minutes), and the AirPods extension (extension/) with ./start extension build
#   4. installs the extension to /Library/Extensions/airpods.hbapp with ./start extension install (which also
#      deletes NanoApps' guard file /Library/Extensions/starting; the iPod restarts), then the app
#
# Options:
#   --nanoapps DIR   use DIR for the NanoApps checkout (default: ./.nanoapps, cloned if missing)
#   --no-apple-art   build without Apple's AirPods pictures and icon art (the page draws generic stand-ins)
#   --yes            do not ask before writing to the iPod
#   -h, --help       this text
set -euo pipefail

NANOAPPS_REPO="https://github.com/nfzerox/NanoApps.git"

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$HERE/.nanoapps"
BUILD_ONLY=0
ASSUME_YES=0
REMOVE=0

say()  { printf '\033[1m==> %s\033[0m\n' "$*"; }
note() { printf '    %s\n' "$*"; }
die()  { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "'$1' is required but not installed"; }

usage() { sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
    case "$1" in
        --nanoapps)      [ $# -ge 2 ] || die "--nanoapps needs a directory"; WORK="$2"; shift 2 ;;
        --build-only)    BUILD_ONLY=1; shift ;;
        --remove)        REMOVE=1; shift ;;
        --restore-stock) die "--restore-stock is gone: this version does not replace NanoApps' resident.
       An iPod set up by an older version runs a patched resident; installing NanoApps (one with resident
       extensions) replaces it." ;;
        --no-apple-art)  export APPLE_ART=0; shift ;;
        --yes|-y)        ASSUME_YES=1; shift ;;
        -h|--help)       usage; exit 0 ;;
        *)               die "unknown option: $1 (try --help)" ;;
    esac
done

need git
need python3
need make

case "$(uname -s)" in
    Darwin|Linux) ;;
    *) die "NanoApps' installer runs on macOS and Linux only" ;;
esac

# --- a NanoApps checkout with resident extensions --------------------------------------------------------
checkout() {   # checkout DIR
    local dir="$1"
    case "$dir" in
        *[[:space:]]*) die "the NanoApps checkout path '$dir' contains a space.
       NanoApps' makefiles cannot build from such a path: use --nanoapps with a path that has no spaces." ;;
    esac
    if [ ! -e "$dir" ]; then
        say "Cloning NanoApps into $dir"
        git clone --quiet "$NANOAPPS_REPO" "$dir"
    fi
    [ -d "$dir/.git" ] || die "$dir exists but is not a git checkout of NanoApps"
    if [ ! -f "$dir/sdk/hb_extension.h" ]; then
        die "$dir is a NanoApps without resident extensions (it has no sdk/hb_extension.h).
       This version of the AirPods app runs as a resident extension and needs a NanoApps that loads them.
       Update the checkout (git -C $dir pull), or point --nanoapps at one that has sdk/hb_extension.h.
       A .nanoapps made by an older version of this installer carries its patch: delete it and run again."
    fi
    # The extension is built, installed and removed with NanoApps' own `./start extension` command (which
    # also builds EXTENSION := 1 images); ask the checkout's start for it rather than guess from its files.
    if ! (cd "$dir" && ./start extension --help >/dev/null 2>&1); then
        die "$dir has sdk/hb_extension.h but its ./start has no 'extension' command.
       Update the checkout (git -C $dir pull) to a NanoApps that can build and install extensions."
    fi
}

patch_file="$HERE/integration/hb_lv_backbuf.patch"

patched() { git -C "$1" apply --reverse --check "$patch_file" >/dev/null 2>&1; }

overlay() {    # overlay DIR: the app-side patch + the app
    local dir="$1"
    if patched "$dir"; then
        note "app-side patch already applied"
    elif git -C "$dir" apply --check "$patch_file" 2>/dev/null; then
        git -C "$dir" apply "$patch_file"
        note "applied integration/hb_lv_backbuf.patch"
    else
        die "integration/hb_lv_backbuf.patch does not apply to $dir (sdk/hb_lv_surface.c edited?).
       Use a clean checkout: --nanoapps <new directory>"
    fi
    mkdir -p "$dir/apps/aap_ctl"
    if command -v rsync >/dev/null 2>&1; then
        rsync -a --delete --exclude build "$HERE/app/aap_ctl/" "$dir/apps/aap_ctl/"
    else
        rm -rf "$dir/apps/aap_ctl"; mkdir -p "$dir/apps/aap_ctl"
        (cd "$HERE/app/aap_ctl" && tar cf - .) | (cd "$dir/apps/aap_ctl" && tar xf -)
    fi
    # The app and the extension share one state layout (magic, ABI, size): the app gets the same header.
    cp "$HERE/extension/hb_aap_shared.h" "$dir/apps/aap_ctl/hb_aap_shared.h"
    if [ "${APPLE_ART:-1}" = 0 ]; then rm -f "$dir/apps/aap_ctl/icon_art.png"; note "left out Apple's artwork (--no-apple-art)"; fi
    note "copied the app (apps/aap_ctl)"
}


confirm() {    # confirm "what is about to happen"
    [ "$ASSUME_YES" = 1 ] && return 0
    printf '\n%s\nContinue? [y/N] ' "$1"
    read -r ans
    case "$ans" in y|Y|yes|YES) return 0 ;; *) echo "Cancelled. Nothing was written to the iPod."; exit 1 ;; esac
}

# --- remove ------------------------------------------------------------------------------------------------
if [ "$REMOVE" = 1 ]; then
    checkout "$WORK"
    confirm "This removes /Library/Extensions/airpods.hbapp (and NanoApps' guard file /Library/Extensions/starting,
if a failed start left one) from the connected iPod nano and restarts it.
The AirPods app then shows 'Update Needed'; delete Apps/AirPods.nanoapp from the iPod's disk to remove it too."
    say "Removing the AirPods extension"
    (cd "$WORK" && ./start extension remove airpods)
    say "Done. NanoApps runs without the AirPods extension."
    exit 0
fi

# --- build ------------------------------------------------------------------------------------------------
checkout "$WORK"
WORK="$(cd "$WORK" && pwd)"
say "Adding the AirPods app to $WORK"
overlay "$WORK"

say "Building the app"
(cd "$WORK" && ./start build aap_ctl)
say "Building the extension"
(cd "$WORK" && ./start extension build "$HERE/extension")

app_bin="$WORK/apps/aap_ctl/build/aap_ctl.hbapp"
ext_bin="$HERE/extension/build/Extensions/airpods.hbapp"
[ -f "$app_bin" ] || die "the app did not build ($app_bin missing)"
[ -f "$ext_bin" ] || die "the extension did not build ($ext_bin missing)"
sum() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -c1-16; else sha256sum "$1" | cut -c1-16; fi; }
note "app       $(wc -c < "$app_bin" | tr -d ' ') bytes  sha256 $(sum "$app_bin")...  $app_bin"
note "extension $(wc -c < "$ext_bin" | tr -d ' ') bytes  sha256 $(sum "$ext_bin")...  $ext_bin"

if [ "$BUILD_ONLY" = 1 ]; then
    say "Build finished. Nothing was written to the iPod."
    exit 0
fi

# --- install ----------------------------------------------------------------------------------------------
confirm "This writes to the connected iPod nano 7G: it installs the AirPods extension to /Library/Extensions,
installs the AirPods app, and restarts the iPod (up to twice). NanoApps' own resident is not changed.
Keep the iPod connected until both steps are done."

say "Installing the AirPods extension (the iPod restarts)"
(cd "$WORK" && ./start extension install "$ext_bin")

say "Installing the AirPods app"
sleep 8        # the iPod has to come back from its restart and show up on USB again
ok=0
for attempt in 1 2 3 4 5 6; do
    if (cd "$WORK" && ./start install aap_ctl); then ok=1; break; fi
    note "attempt $attempt failed (the iPod may still be restarting); waiting..."
    sleep 6
done
[ "$ok" = 1 ] || die "the app did not install. The extension is already installed; run ./install.sh again."

say "Done."
note "On the iPod: pair your AirPods in Settings if you have not, connect them, then open the AirPods app."
note "If something looks wrong, see the Troubleshooting section of the README."
