
disk.img: stage1.img stage2.img
	cat stage1.img stage2.img > disk.img

stage1.img: stage1.asm serial.inc
	nasm -f bin -o stage1.img stage1.asm

stage2.img: stage2.asm serial.inc
	nasm -f bin -o stage2.img stage2.asm

.PHONY: clean
clean:
	rm -f disk.img stage1.img stage2.img
