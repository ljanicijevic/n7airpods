/* Host test for btl_slot_stale (extension/airpods.h): which logger vtable slot values btlog_install() treats as
 * a previous boot's recorder and overwrites. The extension's block can be anywhere in the OS heap, so a wrapper
 * from an earlier boot must be recognised at any heap address, and nothing in the firmware image may be.
 * cc -I extension -o /tmp/test_btlog_slot tools/test_btlog_slot.c */
#include <stdio.h>
#include "airpods.h"

static int fails;
static void expect(uint32_t slot, int want, const char *what)
{
    int got = btl_slot_stale(slot);
    if (got != want) { printf("  FAIL: 0x%08x (%s): stale=%d, want %d\n", slot, what, got, want); fails++; }
}

int main(void)
{
    expect(0x082bff0du, 0, "the stock logger method, in the firmware image");
    expect(0x08438f19u, 0, "another firmware function");
    expect(0x08cffffdu, 0, "just below the OS heap");
    expect(0x08d00001u, 1, "a wrapper at the start of the heap");
    expect(0x09401715u, 1, "a wrapper where the patched resident used to live");
    expect(0x09701715u, 1, "a wrapper above the old 0x09600000 limit");
    expect(0x0a000001u, 1, "a wrapper high in the heap");
    expect(0x0bfffff1u, 1, "a wrapper at the end of DRAM");
    expect(0x0c000001u, 0, "past the end of DRAM");
    expect(0x09701714u, 0, "an even (ARM) address is not our Thumb wrapper");
    expect(0u, 0, "NULL");
    printf(fails ? "%d FAILED\n" : "ALL PASS (0 failures)\n", fails);
    return fails != 0;
}
