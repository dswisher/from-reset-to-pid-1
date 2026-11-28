
.PHONY: pdf clean

pdf: _book/From-Reset-to-PID-1.pdf


_book/From-Reset-to-PID-1.pdf: _quarto.yml index.qmd ../labs/00-snippet/example.asm
	quarto render --to typst


clean:
	rm -rf _book

