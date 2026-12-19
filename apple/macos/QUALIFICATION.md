# HB Olbers — macOS edition qualification

Prior records are historical; they describe earlier names and build identifiers.

The December 17 record below is historical (former product name HB COSMAC).

## Development candidate

Local build: 1.0.0 (1), macOS 14+, universal arm64/x86_64.
Build command: `bash apple/macos/build.sh` (Xcode, local universal Python
3.13 framework, Pillow for the original icon). Runtime is bundled and
initialized in isolated mode with no subprocess or web server. App sandbox
and user-selected read-only file entitlement; no network entitlement.

## Features

- Shared CDP1802/VIP engine and reconstructed interpreter.
- Native SwiftUI front panel with real 64 × 32 display, hexadecimal keypad,
  keyboard mapping, run/pause/reset and CHIP-8 step controls.
- Five bundled programs, bounded binary ROM import, CDP1802 and CHIP-8
  register display, read-only memory monitor.
- Original HB COSMAC app icon and bundled MIT/provenance/Python notices.
- No claim of byte-exact original ROM or cycle-exact hardware.

## Verified December 17, 2026 (Mac Studio)

- Python regression: 378 tests, 377 passed, 1 skipped. Fixed an existing
  launcher assertion that failed for a valid absolute executable path.
- Apple adapter: 4 passed, including deterministic framebuffer/register
  agreement, key state, monitor bounds and safe binary-only imports.
- Embedded bridge smoke: both native arm64 and x86_64 via Rosetta passed.
  Actual display output was 14 lit pixels with identical CPU state after
  60 frames. Smoke also exercises transport, keypad, memory, bundled program
  loads and binary ROM loading.
- Universal binary confirmed by lipo; strict deep ad-hoc codesign verifies.
- Native app process launched and remained running. Maintainer reported
  that the app looks nice. UI automation is not available without macOS
  Accessibility permission; this is not full manual interaction evidence.
- No physical Intel Mac or macOS 14 runtime test claimed.

## Before App Store upload

1. Manual QA: all front-panel controls, keyboard focus/release, resize,
   program picker, local ROM picker, monitor boundaries, display readability,
   VoiceOver, error paths and sustained runtime. Test on macOS 14 and Intel
   hardware where available. Audit CPU/RAM bounds for hostile ROMs.
2. Add final support/privacy pages and in-app help; check URL availability.
   Collect actual app screenshots. Review licensing of every bundled file.
3. Complete the native 1802 workshop integration if included in the first
   release; raw CPU programming, virtual cassette and peripheral expansion
   are not yet shipped in this candidate.
4. Verify App Store signing/provisioning with the intended developer team.
   Local keychain presently exposes Developer ID and Apple Development
   identities but not Apple Distribution/Mac App Distribution or Mac Installer
   Distribution. Do not substitute Developer ID for App Store signing.
5. Produce a properly signed app and store package, validate with Apple's
   upload tooling, create/check the App Store Connect record, fill accurate
   metadata, privacy and age-rating fields, and submit only when all gates pass.


## December 18, 2026 — HB 1802 Lab 1.0.0 (2)

Independent Apple rebrand in isolated clone at upstream main 57de1e5b041d7b4b7cb1c1b09799811148f75d61. Original Apple development tree left unchanged. Full name received preliminary web screening with no exact software conflict identified; not a comprehensive trademark clearance. A similarly named unrelated textile-design lab was found. Keep compatibility terminology and historical MIT/provenance notices; do not include RCA branding or claim affiliation. Existing package and CLI identifiers remain compatible.

Verified on Mac Studio:
- Python 3.13.7 regression: 378 discovered, 377 passed, one skipped, zero failures.
- Extended adapter suite: 7 passed, including all keypad bits, memory and size bounds, 64 deterministic random binary ROMs (12 tick attempts each), recovery and 3,600-frame sustained run.
- Final universal app: arm64/x86_64 ad-hoc signature and strict deep verification passed; native and Rosetta smoke outputs match (14 lit pixels, 555712 guest clocks after 60 frames).
- Final reduced bundle excludes separate command-line, system installation, web and terminal frontends. Core and standard runtime are bundled. Ordinary application process remained alive for eight seconds; that is startup evidence only, not manual UI or accessibility coverage.
- Sandboxed with user-selected read-only access; no network entitlement. New product title, executable, identifier, banner and icon filenames. No change to emulator core or existing public package identifiers.

Evidence: sibling QA directory logs regression.log, adapter-extended.log, build-minimal.log, minimal-arm64.log, minimal-x86_64.log and minimal-launch.result.

**Release status: HOLD.** No App Store distribution or installer signing identity available in the tested keychain; ad-hoc build is not submission-ready. No physical Intel or macOS 14 runtime verification, complete interactive UI/accessibility QA, formal international trademark clearance, full bundled provenance review, final public support/privacy links, screenshots or App Store validation. See APP_STORE_PREPARATION.md.


## December 18 — HB Olbers 1.0.0 (3)

Maintainer selected HB Olbers after preliminary name screening. The name commemorates Heinrich Wilhelm Olbers' discovery of Pallas in 1802. Prior brand names are retained solely in historical records and provenance. Existing CLI, Python package, desktop integration identifiers and genuine historical machine terminology remain compatible.

Mac Studio on macOS 27.3: fresh regression 377 passed, one skipped, no failures (378 discovered); extended adapter 7/7 passed, including random ROM recovery and 3600-frame run. Universal build completed, strict ad-hoc signature verified, native and Rosetta smoke outputs identical, ordinary UI launch survived eight seconds. New bundle identifier com.honeybadgeruniverse.hbolbers. No core algorithm changes. App Store signing still blocked by missing proper distribution identities; interactive UX, full rights review and external platform checks remain release gates. Logs: regression.log, adapter.log, build.log, arm64.log, x86_64.log and startup.result in the QA directory.
