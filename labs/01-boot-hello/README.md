# Building boot.img

Should you need/want to rebuild boot.img, you will need an assembler (nasm).
On macOS, you can use Homebrew to install it:

```bash
brew install nasm
```

Once installed, you can use the included `Makefile` to build:

```bash
make
```

