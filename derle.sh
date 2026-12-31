#!/bin/bash
# Uygulamayı derler ve imzasız Bilardo.ipa dosyasını cikti klasörüne koyar.
set -euo pipefail
cd "$(dirname "$0")"
xcodebuild -version
rm -rf cikti build && mkdir -p cikti build/Payload
xcodebuild -project Bilardo.xcodeproj -scheme Bilardo -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath build/telefon \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
cp -R build/telefon/Build/Products/Release-iphoneos/Bilardo.app build/Payload/
test -f build/Payload/Bilardo.app/index.html
(cd build && zip -qry ../cikti/Bilardo.ipa Payload)
ls -lh cikti
