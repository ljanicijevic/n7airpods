/* airpods.c — entry of the AirPods resident extension (/Library/Extensions/airpods.hbapp).
 *
 * The AAP channel has to be opened and kept from the resident's context: the L2CAP control block
 * keeps pointers to the receive callback and its buffers, and an app's image is unloaded with its
 * heap arena (see aap_transport.c). A resident extension lives for the rest of the boot, so the
 * modules run here without a patched resident. The resident calls this entry once per boot, on the
 * UI task, after its own firmware fixes; it then calls airpods_poll() at the top of every Home
 * action dispatch, and the app finds the state with hb_extension_find(AIRPODS_EXT_ID).
 */
#include "hb_sdk.h"
#include "hb_shared.h"
#include "hb_extension.h"
#include "hb_aap_shared.h"
#include "airpods.h"

#define AIRPODS_EXT_ID  HB_EXTENSION_ID('A', 'A', 'P', '2')

/* The firmware's boot report block. btlog.c's ring address goes in its one free word (the resident's
 * launch log ends at 0x14c and the words from 0x150 up are taken), where tools/btlog.py reads it over
 * USB. Written only when the block carries its magic, as the resident does. */
#define BOOT_REPORT_BASE        0x086c9b84u
#define BOOT_REPORT_MAGIC_OFF   0x2cu
#define BOOT_REPORT_MAGIC       0x32505452u
#define BOOT_REPORT_BTLOG_OFF   0x14cu

static void boot_report(uint32_t offset, uint32_t value)
{
    if (*(volatile uint32_t *)(BOOT_REPORT_BASE + BOOT_REPORT_MAGIC_OFF) != BOOT_REPORT_MAGIC)
        return;
    *(volatile uint32_t *)(BOOT_REPORT_BASE + offset) = value;
    __asm__ volatile("dsb sy" : : : "memory");
}

/* AAP channel upkeep. Home dispatch is the context where opening the channel is known safe (the
 * app's own heap context killed the device). No-op until an AVDTP link to the AirPods exists. While
 * the app is in the foreground Home dispatch is quiet, so the app drives the same function through
 * hb_aap_state_t.poll. */
static void airpods_poll(void)
{
    (void)hb_aap_poll();
}

static hb_extension_t s_ext = {
    .magic   = HB_EXTENSION_MAGIC,
    .version = HB_EXTENSION_VERSION,
    .size    = sizeof(hb_extension_t),
    .id      = AIRPODS_EXT_ID,
    .poll    = airpods_poll,
};

const hb_extension_t *payload_entry(const hb_extension_host_t *host)
{
    if (!hb_extension_host_ok(host))
        return 0;
    /* hb_trace_log() and the other SDK calls go through hb_shared. */
    hb_shared = host->shared;

    hb_aap_init();
    {   /* BT flight recorder (btlog.c): observation only; /Apps/Data/btlog.off disables */
        int btl = btlog_install();
        hb_trace_log("BTLOG   ", (uint32_t)btl, btlog_block());
        boot_report(BOOT_REPORT_BTLOG_OFF, btlog_block());
    }
    {   /* Device-ID record: Apple's Bluetooth-SIG vendor id (did_spoof.c); /Apps/Data/did.on enables (off by default) */
        int did = did_spoof_install();
        hb_trace_log("DIFIX   ", (uint32_t)did, 0);
    }

    s_ext.state = hb_aap_state();
    return &s_ext;
}
