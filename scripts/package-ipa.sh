#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "== Generating Xcode project =="
xcodegen generate

echo "== Building Release iphoneos (arm64) =="
rm -rf build/DerivedData build/Payload dist
xcodebuild build \
  -project LayarTV.xcodeproj \
  -scheme LayarTV \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build/DerivedData \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  AD_HOC_CODE_SIGNING_ALLOWED=YES

APP_SRC="build/DerivedData/Build/Products/Release-iphoneos/LayarTV.app"
if [ ! -d "$APP_SRC" ]; then
  echo "ERROR: LayarTV.app not found at $APP_SRC"
  exit 1
fi
if [ ! -f "$APP_SRC/Assets.car" ]; then
  echo "ERROR: Assets.car not compiled inside LayarTV.app"
  exit 1
fi

echo "== Staging Payload and sealing entitlements with ldid =="
mkdir -p build/Payload dist
cp -R "$APP_SRC" build/Payload/LayarTV.app

ldid -SApp/LayarTV.entitlements "build/Payload/LayarTV.app/LayarTV"

echo "== Creating LayarTV-1.0.0-ios.ipa =="
ditto -c -k --sequesterRsrc --keepParent build/Payload dist/LayarTV-1.0.0-ios.ipa

ls -lh dist/LayarTV-1.0.0-ios.ipa
unzip -l dist/LayarTV-1.0.0-ios.ipa | head -n 40
