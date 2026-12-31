#!/bin/bash
# Uygulamayı bulut Mac'teki sanal iPhone'da açar ve ekran görüntüsünü alır.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p cikti
xcodebuild -quiet -project Bilardo.xcodeproj -scheme Bilardo -configuration Release \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build/sanal \
  CODE_SIGNING_ALLOWED=NO build
TELEFON=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
cihaz = json.load(sys.stdin)["devices"]
print([d["udid"] for surum in sorted(cihaz) if ".iOS-" in surum for d in cihaz[surum] if d["name"].startswith("iPhone")][-1])')
xcrun simctl boot "$TELEFON"
xcrun simctl bootstatus "$TELEFON" -b
xcrun simctl install "$TELEFON" build/sanal/Build/Products/Release-iphonesimulator/Bilardo.app
xcrun simctl launch "$TELEFON" com.kosesalon.bilardo
sleep 15
xcrun simctl io "$TELEFON" screenshot cikti/ekran.png
