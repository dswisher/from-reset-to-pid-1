
boot.img: boot.asm
	nasm -f bin -o boot.img boot.asm

.PHONY: run

QEMU := qemu-system-x86_64
QEMU_FLAGS := -accel tcg -nographic -nic none

# Build the image if needed, then boot it. To quit QEMU, press Ctrl+A, then x.
run: boot.img
	$(QEMU) $(QEMU_FLAGS) -drive file=$<,format=raw
