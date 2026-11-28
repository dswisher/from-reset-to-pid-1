---
type: story
color: blue
priority: high
done: 2026-11-28
---

# Set up the Quarto book and render a named assembly excerpt

Generate a Typst PDF from a minimal Quarto book that pulls one named
region from an assembly file at render time.

## Walkthrough

1. [Install Quarto](https://quarto.org/docs/get-started/) and check `quarto --version`. Quarto bundles Typst; you don't need LaTeX.
2. Create `book/` and `labs/` as siblings. Following the [Quarto book guide](https://quarto.org/docs/books/), start with `book/_quarto.yml` (`project.type: book`) and `book/index.qmd`. Enable `format: typst` and get a plain PDF rendering first: run `quarto render --to typst` from `book/`.
3. Add a short, assembleable example at `labs/00-snippet/example.asm`. Mark a region with `; start snippet example` and `; end snippet example`. Leave at least one line of assembly outside the markers so you can tell whether the filter extracted the region or included the entire file.
4. From `book/`, run `quarto add quarto-ext/include-code-files` and register `include-code-files` under `filters` in `_quarto.yml`. In `index.qmd`, add an empty fenced code block using `include="../labs/00-snippet/example.asm"` and `snippet="example"`. Render again and inspect the PDF.
5. Try a bad file path and a bad snippet name separately. The [upstream filter](https://github.com/quarto-ext/include-code-files/blob/main/_extensions/include-code-files/include-code-files.lua) warns and skips missing files and can fall back to the full file when a region is missing. Make the installed filter fail with a useful error in both cases, then restore the good reference and render again.

## Acceptance criteria

- [x] The book and lab source live in `book/` and `labs/` respectively. The README documents the render command and where to find the PDF.
- [x] The PDF shows only the named assembly region. A visible source edit appears on rerender without touching the manuscript.
- [x] A missing source file and a missing named region each cause the render to exit nonzero with a useful diagnostic. The valid reference renders again after both tests.

HTML and GitHub Pages are still publishing targets, but aren't required for this first PDF check.
