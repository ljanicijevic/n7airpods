# The AirPods resident extension: one relocatable image the resident loads from
# /Library/Extensions/airpods.hbapp once per boot (see the NanoApps checkout's
# sdk/hb_extension.h).
#
#     make NANOAPPS=/path/to/NanoApps
#
# builds build/airpods.hbapp and the install-ready slot build/Extensions/airpods.hbapp.
NANOAPPS ?= ../.nanoapps
NANOAPPS := $(abspath $(NANOAPPS))
ifneq ($(words $(NANOAPPS)),1)
  $(error the NanoApps checkout path "$(NANOAPPS)" contains a space; NanoApps' makefiles cannot build from such a path, so use a checkout whose path has none)
endif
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

# make only compares file times, so a build made against another checkout (or an
# older one) can look up to date. build/nanoapps.id names the checkout the build
# used, its commit, and a checksum of the SDK and tools it is built and wrapped
# with (the ABI and firmware words come from sdk/hb_runtime_compat.h). When that
# differs, the outputs are deleted here, while the makefile is read and before make
# looks at any file, so the rebuild does not depend on file times.
NANOAPPS_ID := $(NANOAPPS) $(shell git -C $(NANOAPPS) rev-parse HEAD 2>/dev/null) \
               $(shell cat $(sort $(wildcard $(NANOAPPS)/sdk/*.h)) $(SDK_SRCS_ONLY) \
                 $(NANOAPPS)/tools/mkrelocapp.py $(NANOAPPS)/tools/wrap_resident_slot.py | cksum)
ifneq ($(strip $(shell cat build/nanoapps.id 2>/dev/null)),$(strip $(NANOAPPS_ID)))
  $(shell rm -f build/$(APP_NAME).reloc.elf build/$(APP_NAME).hbapp build/Extensions/$(APP_NAME).hbapp; \
          mkdir -p build && echo '$(strip $(NANOAPPS_ID))' > build/nanoapps.id)
endif

include $(NANOAPPS)/sdk/hb_app.mk

# The loader reads extensions in the resident slot format (HRL1 image, version
# words, checksum).
SLOT := $(BUILD)/Extensions/$(APP_NAME).hbapp
all: $(SLOT)
$(SLOT): $(BUILD)/$(APP_NAME).hbapp $(NANOAPPS)/tools/wrap_resident_slot.py
	@mkdir -p $(dir $@)
	$(PYTHON) $(NANOAPPS)/tools/wrap_resident_slot.py $< $@
