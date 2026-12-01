STAGE2_LOAD := 0x8000
STAGE2_SECTORS := 1
CROSS_COMPILE := i686-elf-

.DELETE_ON_ERROR:
.PHONY: clean run

disk.img: stage1.img stage2.img
	cat $^ > $@

stage1.img: stage1.asm serial.inc Makefile
	nasm -f bin -DSTAGE2_LOAD=$(STAGE2_LOAD) \
		-DSTAGE2_SECTORS=$(STAGE2_SECTORS) -o $@ $<

stage2-asm.o: stage2.asm serial.inc Makefile
	nasm -f elf32 -o $@ $<

stage2-c.o: stage2.c Makefile
	$(CROSS_COMPILE)gcc -Os -Wall -Wextra -ffreestanding \
		-fno-pie -fno-stack-protector \
		-fno-unwind-tables -fno-asynchronous-unwind-tables -c -o $@ $<

stage2.elf: stage2-asm.o stage2-c.o stage2.ld Makefile
	$(CROSS_COMPILE)ld --defsym=STAGE2_LOAD=$(STAGE2_LOAD) \
		-T stage2.ld -o $@ $(filter %.o,$^)

stage2.bin: stage2.elf
	$(CROSS_COMPILE)objcopy -O binary $< $@

stage2.img: stage2.bin Makefile
	@set -e; \
	size=$$(wc -c < $<); \
	limit=$$((512 * $(STAGE2_SECTORS))); \
	if [ "$$size" -gt "$$limit" ]; then \
		printf 'stage 2 is %d bytes; stage 1 reads only %d bytes\n' \
			"$$size" "$$limit" >&2; \
		exit 1; \
	fi; \
	cp $< $@; \
	dd if=/dev/zero bs=1 count="$$((limit - size))" >> $@ 2>/dev/null

clean:
	rm -f disk.img stage1.img stage2.img stage2.bin stage2.elf stage2-asm.o stage2-c.o

QEMU := qemu-system-x86_64
QEMU_FLAGS := -accel tcg -nographic -nic none

# Build the image if needed, then boot it. To quit QEMU, press Ctrl+A, then x.
run: disk.img
	$(QEMU) $(QEMU_FLAGS) -drive file=$<,format=raw
