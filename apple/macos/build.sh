#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
SRC="$PWD/apple/macos"
PY="/Library/Frameworks/Python.framework/Versions/3.13"
OUT="$PWD/build/apple-macos"
APP="$OUT/HB 1802 Lab.app"
mkdir -p "$OUT"
test -f "$PY/Python"
if [[ -d "$APP" ]]; then mv "$APP" "$OUT/HB 1802 Lab.previous.$(date +%s).app"; fi
mkdir -p "$APP/Contents/"{MacOS,Frameworks,Resources/python,Resources/engine}
R="$APP/Contents/Resources"
cp "$SRC/Info.plist" "$APP/Contents/Info.plist"
python3 "$SRC/make_icon.py" "$OUT"
iconutil -c icns "$OUT/HB1802Lab.iconset" -o "$R/HB1802Lab.icns"
cp "$PY/Python" "$APP/Contents/Frameworks/libPython.dylib"
chmod u+w "$APP/Contents/Frameworks/libPython.dylib"
install_name_tool -id @rpath/libPython.dylib "$APP/Contents/Frameworks/libPython.dylib"
rsync -a --exclude=site-packages --exclude=test --exclude=tests --exclude=__pycache__ --exclude=lib-dynload --exclude=idlelib --exclude=tkinter --exclude=ensurepip --exclude=config-3.13-darwin "$PY/lib/python3.13/" "$R/python/"
mkdir -p "$APP/Contents/Frameworks/python-modules"
for module in _random math _bisect _sha2 _sha1 _sha3 _md5 _blake2 _struct _json binascii zlib select _datetime unicodedata _opcode _typing array _heapq _pickle _csv _statistics; do
  for f in "$PY/lib/python3.13/lib-dynload/$module."*.so; do
    [[ -f "$f" ]] || continue
    cp "$f" "$APP/Contents/Frameworks/python-modules/"
  done
done
# Only the in-process emulation core is shipped. Desktop installers, CLI,
# web and terminal frontends are not part of the Apple edition.
mkdir -p "$R/engine/chip8"
for module in __init__ assembler constants cosmac1802 emulator machine vip vipasm vipfirmware; do
  cp "chip8/$module.py" "$R/engine/chip8/"
done
rsync -a chip8/lib/ "$R/engine/chip8/lib/"
cp "$SRC/frontpanel.py" "$R/engine/"
mkdir -p "$R/engine/programs"
for n in bounce countdown collision_lab keypad_probe; do cp "examples/$n.ch8" "$R/engine/programs/"; done
cp LICENSE "$R/HB-1802-LAB-LICENSE.txt"
cp NOTICE "$R/HB-1802-LAB-NOTICE.txt"
cp "$PY/lib/python3.13/LICENSE.txt" "$R/PYTHON-LICENSE.txt"
for arch in arm64 x86_64; do
  xcrun clang -arch "$arch" -mmacosx-version-min=14.0 -I"$PY/Headers" -c "$SRC/VIPBridge.c" -o "$OUT/bridge-$arch.o"
  xcrun swiftc -parse-as-library -target "$arch-apple-macosx14.0" -import-objc-header "$SRC/VIPBridge.h" "$SRC/HB1802LabApp.swift" "$OUT/bridge-$arch.o" -F"/Library/Frameworks" -framework Python -Xlinker -rpath -Xlinker @executable_path/../Frameworks -o "$OUT/HB1802Lab-$arch"
done
lipo -create "$OUT/HB1802Lab-arm64" "$OUT/HB1802Lab-x86_64" -output "$APP/Contents/MacOS/HB1802Lab"
install_name_tool -change "$PY/Python" @rpath/libPython.dylib "$APP/Contents/MacOS/HB1802Lab"
for f in "$APP/Contents/Frameworks/python-modules/"*.so; do codesign --force --sign - "$f"; done
codesign --force --sign - "$APP/Contents/Frameworks/libPython.dylib"
codesign --force --sign - --entitlements "$SRC/HB1802Lab.entitlements" "$APP"
codesign --verify --deep --strict "$APP"
"$APP/Contents/MacOS/HB1802Lab" --smoke-test
echo "$APP"
