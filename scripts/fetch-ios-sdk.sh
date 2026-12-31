#!/usr/bin/env bash
# Downloads the prebuilt BoxoSDK for iOS into ios/Frameworks.
# The frameworks are not stored in git. They are added to the npm package by the "prepack" script.
set -euo pipefail

VERSION="1.36.2"
COMMIT="c6b258bd6631c240912acacc4f53f7a1ee840d59"
REPO="https://github.com/Appboxo/boxo-ios-spm.git"

DEST="$(cd "$(dirname "$0")/.." && pwd)/ios/Frameworks"
MARKER="$DEST/.version"

if [ "$(cat "$MARKER" 2>/dev/null || true)" = "$COMMIT" ] &&
  [ -f "$DEST/BoxoSDK.xcframework/Info.plist" ] &&
  [ -f "$DEST/Lottie.xcframework/Info.plist" ]; then
  echo "BoxoSDK $VERSION is already in ios/Frameworks"
  exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$VERSION" "$REPO" "$TMP/sdk"

ACTUAL="$(git -C "$TMP/sdk" rev-parse HEAD)"
if [ "$ACTUAL" != "$COMMIT" ]; then
  echo "error: tag $VERSION points to $ACTUAL, expected $COMMIT" >&2
  exit 1
fi

rm -rf "$DEST"
mkdir -p "$DEST"
cp -R "$TMP/sdk/BoxoSDK.xcframework" "$TMP/sdk/Lottie.xcframework" "$DEST/"
echo "$COMMIT" > "$MARKER"
echo "BoxoSDK $VERSION is saved to ios/Frameworks"
