# HB 1802 Lab native macOS development build

The SwiftUI front panel embeds the existing VIP engine via isolated CPython
3.13. The universal app bundles the emulator and runtime: no installed Python,
server or network access is needed for use.

Build with Xcode, the local universal Python 3.13 framework and Pillow:

```sh
bash apple/macos/build.sh
PYTHONPATH="$PWD" python3 apple/macos/test_frontpanel.py -v
python3 -m unittest discover -q
```

The build produces `build/apple-macos/HB 1802 Lab.app`, ad-hoc signs it using
the sandbox entitlements, checks the signature and runs a real emulator
smoke test. This is not an App Store distribution signature.

See [qualification and release checklist](QUALIFICATION.md) for test
results, scope, limitations and submission gates.

The Apple edition is branded **HB 1802 Lab** (formerly HB COSMAC). Historical RCA COSMAC VIP references describe compatibility only; this software is independent and is not affiliated with RCA or its successors. Existing upstream package names and attribution are retained.
