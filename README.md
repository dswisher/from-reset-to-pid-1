# From Reset to PID 1

Build a small Unix-like operating system from scratch in QEMU, starting with a
boot sector that prints a greeting and working up to a kernel, a shell, and a
text game compiled inside the guest. Linux is a reference, not a compatibility
target. See the [book outline](book/outline.md) for the roadmap.


## Documenting the Journey

I am going to try and document the journey, mainly for future me, as I tend to set projects aside for long periods of time.
Right now, I plan to use [Quarto](https://quarto.org/) to generate the documentation, in [book form](https://quarto.org/docs/books/).
I installed Quarto with homebrew:

```shell
brew install quarto
```

To generate the book PDF, go into the `book` directory and use the Makefile:

```shell
cd book
make pdf
```

The PDF is written to `book/_book/From-Reset-to-PID-1.pdf`.

To preview the HTML version while editing, run `make serve` in the same directory.

I am using the following add-ins:

* [include-code-files](https://github.com/quarto-ext/include-code-files)


## Project Board

Work is tracked as Markdown cards in the `project-board` directory, using
[markban](https://github.com/dswisher/markban). View the board with:

```sh
markban view project-board
```

The board uses colors to indicate work category, not status. The board columns indicate status.

- **Purple** - Code tasks
- **Blue** - Documentation tasks
- **Yellow** - Bugs


## Inspiration

* Linux from Scratch
* [Rob Landley's Talks](https://landley.net/talks/), specifically [Tutorial: Building the Simplest Possible Linux System](https://www.youtube.com/watch?v=Sk9TatW9ino). His [home page](https://landley.net/) has other interesting bits.
* OSDev Wiki: [Creating an Operating System](https://wiki.osdev.org/Creating_an_Operating_System)
* [Operating Systems: Three Easy Pieces](http://ostep.org/) by Remzi H. Arpaci-Dusseau and Andrea C. Arpaci-Dusseau, also on Kindle

