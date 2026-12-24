#!/usr/bin/env bash
# Builds an unsigned IPA on macOS (Flutter + Xcode); sign it with your own identity.
# The version comes from app/pubspec.yaml. Optional: CLAW_PAIRED_HOSTS="a.example=b.example".
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/app"
VERSION="$(sed -n 's/^version: *//p' pubspec.yaml)"
NAME="${VERSION%+*}" BUILD="${VERSION#*+}"
REVISION="${CLAW_REVISION:-$(git rev-parse --short=12 HEAD)}"
flutter pub get ${FLUTTER_OFFLINE:+--offline}
flutter build ios --release --no-codesign --no-pub \
  --dart-define=CLAW_GO_VERSION="$VERSION" \
  --dart-define=APP_SOURCE_REVISION="$REVISION" \
  --dart-define=CLAW_PAIRED_HOSTS="${CLAW_PAIRED_HOSTS:-}"
OUT="$ROOT/build" IPA="Claw-Go-$NAME-$BUILD-unsigned.ipa"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$OUT" "$STAGE/Payload"
cp -R build/ios/iphoneos/Runner.app "$STAGE/Payload/"
# Debug symbols name folders on the build machine.
strip -S -x "$STAGE/Payload/Runner.app/Runner" "$STAGE/Payload/Runner.app/PlugIns/ClawLive.appex/ClawLive" 2>/dev/null
rm -f "$OUT/$IPA"
(cd "$STAGE" && zip -qry "$OUT/$IPA" Payload)
python3 - "$OUT/$IPA" "$NAME" "$BUILD" <<'PY'
import hashlib, pathlib, plistlib, sys, zipfile
path, name, build = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
with zipfile.ZipFile(path) as z:
    app = plistlib.loads(z.read('Payload/Runner.app/Info.plist'))
    live = plistlib.loads(z.read('Payload/Runner.app/PlugIns/ClawLive.appex/Info.plist'))
for info in (app, live):
    assert (info['CFBundleShortVersionString'], info['CFBundleVersion']) == (name, build), info
assert live['CFBundleIdentifier'] == app['CFBundleIdentifier'] + '.ClawLive'
digest = hashlib.sha256(path.read_bytes()).hexdigest()
path.with_name(path.name + '.sha256').write_text(f'{digest}  {path.name}\n')
print(f'{path}  {path.stat().st_size / 1e6:.1f} MB')
PY
