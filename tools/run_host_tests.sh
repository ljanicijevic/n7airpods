#!/bin/sh
# run_host_tests.sh - the unit tests that run on the desktop (no iPod needed).
#
#   tools/run_host_tests.sh
#
# They build the extension's modules with the host compiler against tools/host_shim; no NanoApps checkout
# is needed. Exits non-zero if a test fails to build or fails.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT

echo "== AES-128 (FIPS-197 / SP 800-38A vectors)"
cc -O1 -Wall -Wextra -I extension -o "$T/aes" tools/test_aes128.c extension/aes128.c
"$T/aes"

echo "== BLE advertisement parser (captured AirPods Pro 2 advertisements + an encrypted synthetic one)"
cc -O1 -Wall -I tools/host_shim -I extension \
   -DREAL_ADVERTS_INC="\"$ROOT/tools/fixtures/real_adverts.inc\"" \
   -o "$T/le" tools/test_aap_le.c tools/host_shim/test_enc.c extension/aap_le.c extension/aes128.c
"$T/le"

echo "== flight recorder: which vtable slot values count as a previous boot's recorder"
cc -O1 -Wall -Wextra -I extension -o "$T/slot" tools/test_btlog_slot.c
"$T/slot"

echo "all host tests passed"
