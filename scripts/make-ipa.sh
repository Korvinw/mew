#!/usr/bin/env bash
# Builds an IPA on a Mac with Xcode 16 or newer.
#
# The app and widget are ad-hoc signed with their App Group entitlement
# embedded. The signature does not install on a device by itself: iloader,
# SideStore or AltStore replace it with the user's certificate and register
# the App Group under the user's Apple ID.
#
# Usage: ./scripts/make-ipa.sh
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"

BUILD_DIR="${TMPDIR:-/tmp}/mewpet-build"

xcodebuild \
  -project MewPet.xcodeproj \
  -scheme MewPet \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$BUILD_DIR" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" \
  build

APP="$BUILD_DIR/Build/Products/Release-iphoneos/MewPet.app"
if [ ! -d "$APP" ]; then
  echo "App bundle not found at $APP" >&2
  exit 1
fi

rm -rf "$BUILD_DIR/Payload"
mkdir -p "$BUILD_DIR/Payload"
cp -R "$APP" "$BUILD_DIR/Payload/"

codesign -f -s - --entitlements "$ROOT/Config/MewPetWidgets.entitlements" \
  "$BUILD_DIR/Payload/MewPet.app/PlugIns/MewPetWidgets.appex"
codesign -f -s - --entitlements "$ROOT/Config/MewPet.entitlements" \
  "$BUILD_DIR/Payload/MewPet.app"

for bundle in "$BUILD_DIR/Payload/MewPet.app" "$BUILD_DIR/Payload/MewPet.app/PlugIns/MewPetWidgets.appex"; do
  if ! codesign -d --entitlements :- "$bundle" 2>/dev/null | grep -q "group.com.mewpet.app"; then
    echo "App Group entitlement is missing in $bundle" >&2
    exit 1
  fi
done

OUT="$ROOT/MewPet-unsigned.ipa"
rm -f "$OUT"
(cd "$BUILD_DIR" && zip -qry "$OUT" Payload)

echo "Ready: $OUT"
