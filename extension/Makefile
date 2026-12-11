# The AirPods resident extension: one relocatable image the resident loads from
# /Library/Extensions/airpods.hbapp once per boot (see the NanoApps checkout's
# sdk/hb_extension.h).
#
#     make NANOAPPS=/path/to/NanoApps
#
# builds build/airpods.hbapp and the install-ready slot build/Extensions/airpods.hbapp.
NANOAPPS ?= ../.nanoapps
NANOAPPS := $(abspath $(NANOAPPS))
ifeq ($(wildcard $(NANOAPPS)/sdk/hb_extension.h),)
  $(error $(NANOAPPS) has no sdk/hb_extension.h: build against a NanoApps with resident extensions (NANOAPPS=...))
endif

APP_NAME := airpods
SRCS     := airpods.c aap_transport.c aap_le.c aes128.c btlog.c did_spoof.c
RELOC    := 1

# Only the SDK parts the modules call: the trace ring, uptime, file checks, the OS
# heap, the stock-bytes function patcher (and the cache maintenance it needs, in
# hb_reloc.c), and the freestanding memory functions.
SDK_SRCS_ONLY := $(addprefix $(NANOAPPS)/sdk/,hb_shared.c hb_trace.c hb_time.c hb_fs.c \
                 hb_heap.c hb_silver_uitask.c hb_reloc.c hb_blob_mem.c)

include $(NANOAPPS)/sdk/hb_app.mk

# The loader reads extensions in the resident slot format (HRL1 image, version
# words, checksum).
SLOT := $(BUILD)/Extensions/$(APP_NAME).hbapp
all: $(SLOT)
$(SLOT): $(BUILD)/$(APP_NAME).hbapp $(NANOAPPS)/tools/wrap_resident_slot.py
	@mkdir -p $(dir $@)
	$(PYTHON) $(NANOAPPS)/tools/wrap_resident_slot.py $< $@
