# HB Olbers — proposed App Store listing

Status: development candidate, not submitted.

- Name: HB Olbers
- Subtitle: CDP1802 and CHIP-8 emulator
- Category: Education
- Version: 1.0.0 (3)
- Bundle ID: com.honeybadgeruniverse.hbolbers (new identifier; register only after clearance)
- Minimum OS: macOS 14.0 (runtime qualification outstanding)
- Suggested price: US $4.99 one time (maintainer decision)

## Description

Named for astronomer Heinrich Wilhelm Olbers, who discovered Pallas in 1802. Explore the CDP1802 architecture and CHIP-8 programs in a native Mac front panel. Run five built-in demonstrations, pause and step CHIP-8 execution, interact with hexadecimal keys, inspect registers and memory, or open a compatible binary CHIP-8 program you are entitled to use. All emulation takes place locally. No account or network connection is required.

The emulator uses independently reconstructed VIP-compatible firmware, not an original RCA ROM. It is not affiliated with RCA or its successors. The Apple edition does not include the separate native assembler workshop interface or claim cycle-exact hardware reproduction.

## Privacy policy draft

HB Olbers processes emulation state and explicitly selected local ROM files on the device. The application has no networking entitlement, account, advertising, telemetry or analytics integration. It does not transmit user-selected ROM files. User-selected file access is read-only; no proprietary ROM is bundled. For support, contact Honey Badger Universe LLC through its official support page. Publish and verify the final support and privacy URLs before submission. Review actual App Store privacy declarations and applicable SDK manifests against the final signed binary.

## Review notes draft

Use Programs > Front panel demo and Run to observe the built-in program; Pause, Step CHIP-8 and Reset exercise the emulator. Other built-in examples are available in Programs. Open ROM accepts bounded binary CHIP-8 data, not host executable code; provide your own lawfully obtained program. No login or internet access is needed. The built-in firmware and programs work offline. Guest execution is mediated by a bounded emulation engine and does not execute native host code.

## Release checklist

- Complete trademark clearance, including relevant territories.
- Verify license and provenance of all shipped source, bundled examples and runtime; retain MIT, upstream and Python notices.
- Complete interactive Mac UI/accessibility QA and actual screenshots.
- Qualify macOS 14 on physical hardware, Intel if marketed.
- Verify final privacy manifest requirements and declarations; publish support/privacy URLs.
- Register the correct Apple developer team, distribution certificate, installer identity and App ID; package and validate with Apple tooling. No signature substitution.
- Set price, category, age rating, territories and all metadata in App Store Connect only after owner approval.
- No submission until all gates pass.
