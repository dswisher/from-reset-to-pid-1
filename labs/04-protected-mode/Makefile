
disk.img: stage1.img stage2.img
	cat stage1.img stage2.img > disk.img

stage1.img: stage1.asm serial.inc
	nasm -f bin -o stage1.img stage1.asm

stage2.img: stage2.asm serial.inc
	nasm -f bin -o stage2.img stage2.asm

.PHONY: clean run
clean:
	rm -f disk.img stage1.img stage2.img

QEMU := qemu-system-x86_64
QEMU_FLAGS := -accel tcg -nographic -nic none

# Build the image if needed, then boot it. To quit QEMU, press Ctrl+A, then x.
run: disk.img
	$(QEMU) $(QEMU_FLAGS) -drive file=$<,format=raw
