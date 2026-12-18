![HB COSMAC](hb-classic-banner.svg)

# HB COSMAC

An emulator of the RCA COSMAC VIP, with CHIP-8 as its primary application.
It emulates the CDP1802 processor, memory, display and keypad, and executes
a source-built CHIP-8 interpreter as 1802 firmware. A separate native CHIP-8
engine supports additional SUPER-CHIP features.

The VIP model is a functional reconstruction, not a cycle-exact hardware replica
or a byte-for-byte copy of the historical RCA ROM.

## Getting started

```sh
python3 -m chip8 library
python3 -m chip8 run examples/bounce.ch8 --platform vip
```

The desktop application (`python3 -m chip8 gui`) defaults to the VIP platform.
The emulator also includes an assembler, debugger, monitor and program library.

[Instructions](docs/instructions.md) | [User manual](docs/user-manual.md) |
[VIP hardware and firmware](docs/vip.md) | [Programming reference](docs/programmer-reference.md)

[Roadmap](docs/ROADMAP.md)

MIT; see [NOTICE](NOTICE) for provenance and licensing.
