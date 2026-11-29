
.PHONY: serve pdf clean

QUARTO_FILES := _quarto.yml $(wildcard *.qmd)
LAB_FILES    := ../labs/01-boot-hello/boot.asm

serve:
	quarto preview --to html

pdf: _book/From-Reset-to-PID-1.pdf

_book/From-Reset-to-PID-1.pdf: $(QUARTO_FILES) $(LAB_FILES)
	quarto render --to typst

clean:
	rm -rf _book

