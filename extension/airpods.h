/* airpods.h — what the extension's modules call in each other (airpods.c is the entry). */
#ifndef AIRPODS_EXT_H
#define AIRPODS_EXT_H

#include <stdint.h>

/* btlog.c: Bluetooth flight recorder. 0 installed, 1 opted out (/Apps/Data/btlog.off),
 * 2 vtable slot mismatch, 3 no memory, 4 already installed. Observation only. */
int btlog_install(void);
unsigned int btlog_block(void);
/* A mark from our own code on the recorder's timeline (no-op until the recorder is installed). */
void btl_mark(const char *tag, uint32_t a, uint32_t b);
/* 1 when the logger's vtable slot holds what an earlier boot's recorder left there: a Thumb pointer into the
 * OS heap, which starts above the firmware image, up to the end of DRAM. The test cannot assume where that
 * boot's block was: the extension is loaded into whatever heap block the resident gets for it. A stale slot
 * is overwritten, so a warm reboot never keeps calling into a block that has been freed. */
#define BTL_HEAP_LO  0x08d00000u
#define BTL_DRAM_HI  0x0c000000u
static inline int btl_slot_stale(uint32_t slot)
{
    return (slot & 1u) && slot >= BTL_HEAP_LO && slot < BTL_DRAM_HI;
}

/* did_spoof.c: the Device-ID record the stack registers (vendor 0x004C, source Bluetooth SIG, like LibrePods'
 * "VendorID spoofing"). 0 patched, 1 stock bytes did not match, 2 logging only (default; /Apps/Data/did.on enables). */
int did_spoof_install(void);
unsigned did_spoof_calls(void);

/* aap_transport.c: the extension owns the AAP L2CAP channel. hb_aap_state() is the block the app reads. */
void hb_aap_init(void);
int hb_aap_poll(void);
void *hb_aap_state(void);

/* aap_le.c: LE advertisement listener and scan control (state is hb_aap_state_t). */
void aap_le_attach(void *state);
void aap_le_poll(void);
void aap_le_set_key(const unsigned char *key16);
void aap_le_on_adv(unsigned dev, unsigned type, const volatile unsigned char *rpt);

#endif
