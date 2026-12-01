
.PHONY: serve pdf clean

QUARTO_FILES := _quarto.yml $(wildcard *.qmd) $(wildcard filters/*.lua)
LAB_FILES    := $(wildcard ../labs/*/*.asm ../labs/*/*.inc ../labs/*/*.c ../labs/*/*.ld ../labs/*/Makefile)

serve:
	quarto preview --to html

pdf: _book/From-Reset-to-PID-1.pdf

_book/From-Reset-to-PID-1.pdf: $(QUARTO_FILES) $(LAB_FILES)
	quarto render --to typst

clean:
	rm -rf _book
