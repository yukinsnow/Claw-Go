#!/usr/bin/env bash
# Builds release APKs for phones: arm64-v8a (almost all of them) and armeabi-v7a.
# Signed with app/android/key.properties when it exists, otherwise with the debug key.
# The version comes from app/pubspec.yaml. Optional: CLAW_PAIRED_HOSTS="a.example=b.example".
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/app"
VERSION="$(sed -n 's/^version: *//p' pubspec.yaml)"
REVISION="${CLAW_REVISION:-$(git rev-parse --short=12 HEAD)}"
OUT="$ROOT/build"
mkdir -p "$OUT"
flutter pub get ${FLUTTER_OFFLINE:+--offline}
flutter build apk --release --no-pub --split-per-abi --target-platform android-arm64,android-arm \
  --dart-define=CLAW_GO_VERSION="$VERSION" \
  --dart-define=APP_SOURCE_REVISION="$REVISION" \
  --dart-define=CLAW_PAIRED_HOSTS="${CLAW_PAIRED_HOSTS:-}"
for abi in arm64-v8a armeabi-v7a; do
  APK="$OUT/Claw-Go-${VERSION/+/-}-$abi.apk"
  cp "build/app/outputs/flutter-apk/app-$abi-release.apk" "$APK"
  (cd "$OUT" && shasum -a 256 "$(basename "$APK")" >"$APK.sha256")
  ls -lh "$APK"
done
