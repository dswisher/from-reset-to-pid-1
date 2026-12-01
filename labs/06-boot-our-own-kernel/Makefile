# start snippet layout
# Disk layout, in 512-byte sectors: stage 1 at LBA 0, stage 2 at LBA 1,
# and the kernel right after stage 2.
STAGE2_SECTORS := 4
KERNEL_SECTORS := 128

# Memory layout: where each payload lands in guest memory.
STAGE2_LOAD := 0x8000
KERNEL_BUFFER := 0x10000
KERNEL_LOAD := 0x100000

# Passed in EAX so the kernel can tell that our loader started it.
BOOT_MAGIC := 0x31444950
# end snippet layout

CROSS_COMPILE := i686-elf-

DEFINES := -DSTAGE2_LOAD=$(STAGE2_LOAD) -DSTAGE2_SECTORS=$(STAGE2_SECTORS) \
	-DKERNEL_BUFFER=$(KERNEL_BUFFER) -DKERNEL_LOAD=$(KERNEL_LOAD) \
	-DKERNEL_SECTORS=$(KERNEL_SECTORS) -DBOOT_MAGIC=$(BOOT_MAGIC)

CFLAGS := -Os -Wall -Wextra -ffreestanding \
	-fno-pie -fno-stack-protector \
	-fno-unwind-tables -fno-asynchronous-unwind-tables

# Copy a flat binary to $@, padded with zeros to fill $(1) sectors.
# Fail if the binary doesn't fit.
define fit_sectors
	@set -e; \
	size=$$(wc -c < $<); \
	limit=$$((512 * $(1))); \
	if [ "$$size" -gt "$$limit" ]; then \
		printf '%s is %d bytes; only %d bytes are reserved\n' \
			"$<" "$$size" "$$limit" >&2; \
		exit 1; \
	fi; \
	cp $< $@; \
	dd if=/dev/zero bs=1 count="$$((limit - size))" >> $@ 2>/dev/null
endef

.DELETE_ON_ERROR:
.PHONY: clean run

disk.img: stage1.img stage2.img kernel.img
	cat $^ > $@

# Stage 1 and stage 2: the loader.

stage1.img: stage1.asm serial.inc Makefile
	nasm -f bin $(DEFINES) -o $@ $<

stage2-asm.o: stage2.asm serial.inc Makefile
	nasm -f elf32 $(DEFINES) -o $@ $<

stage2-c.o: stage2.c Makefile
	$(CROSS_COMPILE)gcc $(CFLAGS) $(DEFINES) -c -o $@ $<

stage2.elf: stage2-asm.o stage2-c.o stage2.ld Makefile
	$(CROSS_COMPILE)ld --no-warn-rwx-segments --defsym=STAGE2_LOAD=$(STAGE2_LOAD) \
		-T stage2.ld -o $@ $(filter %.o,$^)

stage2.bin: stage2.elf
	$(CROSS_COMPILE)objcopy -O binary $< $@

stage2.img: stage2.bin Makefile
	$(call fit_sectors,$(STAGE2_SECTORS))

# The kernel: built separately and linked at its own address.

kernel-entry.o: kernel-entry.asm Makefile
	nasm -f elf32 $(DEFINES) -o $@ $<

kernel-c.o: kernel.c Makefile
	$(CROSS_COMPILE)gcc $(CFLAGS) $(DEFINES) -c -o $@ $<

kernel.elf: kernel-entry.o kernel-c.o kernel.ld Makefile
	$(CROSS_COMPILE)ld --no-warn-rwx-segments --defsym=KERNEL_LOAD=$(KERNEL_LOAD) \
		-T kernel.ld -o $@ $(filter %.o,$^)

kernel.bin: kernel.elf
	$(CROSS_COMPILE)objcopy -O binary $< $@

kernel.img: kernel.bin Makefile
	$(call fit_sectors,$(KERNEL_SECTORS))

clean:
	rm -f disk.img stage1.img stage2.img stage2.bin stage2.elf \
		stage2-asm.o stage2-c.o \
		kernel.img kernel.bin kernel.elf kernel-entry.o kernel-c.o

QEMU := qemu-system-x86_64
QEMU_FLAGS := -accel tcg -nographic -nic none

# Build the image if needed, then boot it. To quit QEMU, press Ctrl+A, then x.
run: disk.img
	$(QEMU) $(QEMU_FLAGS) -drive file=$<,format=raw
