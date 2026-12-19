# HB Olbers roadmap

HB Olbers is a reimagining of the RCA COSMAC VIP: an approachable virtual
CDP1802 computer with CHIP-8 as its flagship application. The existing
CHIP-8 environment remains available throughout the work. Historical accuracy
matters, but reconstructed firmware and extensions must be labeled as such.

## Current foundation

- CDP1802 core, VIP memory, keypad, display and source-built CHIP-8 firmware.
- Two-pass 1802 assembler used internally to build the interpreter.
- CHIP-8 and native SUPER-CHIP engines, program library, monitor and debugger.
- Partial cassette output recording; not yet a complete tape device.
- Functional VIP model, not cycle-exact hardware or an original RCA ROM image.

## Phase 1 — Native 1802 workshop

- [ ] Boot a raw 1802 program independently of CHIP-8 firmware.
- [ ] Expose the existing assembler to users, including labels, origin and
  segments; load assembled source or bounded binary images.
- [ ] Provide a hex monitor with memory inspection/editing, register display
  (R0–RF, D, DF, Q, T, IE, P, X) and validated PC control.
- [ ] Single-step actual CPU instructions, run/pause/reset, and bounded
  execution; support breakpoints and distinguish CPU clocks from CHIP-8 steps.
- [ ] Include original sample programs and a beginner's 1802 workshop guide.

Qualification: deterministic instruction and monitor tests; address/size
validation and transactional loading; demonstrate one sample that runs,
writes RAM and halts. Existing CHIP-8 regression suite must remain green.

## Phase 2 — Virtual cassette storage

- [ ] Define a small versioned, documented local tape-image format, not a
  claim of compatibility with historical audio cassette recordings.
- [ ] Record, rewind, read and replay bounded bitstreams through documented
  virtual I/O; support safe import/export and reset semantics.
- [ ] Keep tape state independent of ROMs and test round trips, end-of-tape,
  bad input, limits and snapshot/rewind behavior.

## Phase 3 — Expandable virtual hardware

- [ ] Factor a documented device interface for memory and ports; preserve
  existing VIP behavior by default.
- [ ] Add optional, clearly labeled educational devices and configurations.
- [ ] Review interrupt, DMA, EF signals, CPU flag and clock behavior against
  primary CDP1802 documentation and authorized fixtures.
- [ ] Avoid host I/O access from guest programs. Test device isolation,
  deterministic behavior, and backwards compatibility.

## Phase 4 — Apple and desktop experience

- [ ] Native sandboxed macOS app built around the shared verified emulator.
- [ ] Accessible front panel, 1802 monitor, editor/assembler, program library
  and CHIP-8/VIP mode selection, with real CPU and display data.
- [ ] Evaluate iPad/iPhone support after macOS qualification.
- [ ] Verify bundled program and runtime provenance, local-only guest
  execution, packaging, signing, sandbox behavior and Apple review readiness.

The existing desktop and command-line interfaces remain supported. Do not
announce features as shipped until tested; maintain the MIT license and
historical provenance notices. Release only after maintainer approval.
