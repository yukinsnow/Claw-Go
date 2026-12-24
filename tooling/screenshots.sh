#!/usr/bin/env bash
# Shoots the demo app (app/demo/main.dart) on an iOS simulator into build/shots.
#   tooling/screenshots.sh "iPhone 17 Pro"
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE="${1:-iPhone 17 Pro}" OUT="$ROOT/build/shots" ID=io.github.yukinsnow.clawgo
cd "$ROOT/app"
[ -n "${SKIP_BUILD:-}" ] || flutter build ios --simulator --debug --no-pub -t demo/main.dart
xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" >/dev/null
xcrun simctl status_bar "$DEVICE" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl install "$DEVICE" build/ios/iphonesimulator/Runner.app
mkdir -p "$OUT"
# name scene theme dark
SHOTS="${SHOTS:-chat:chat:: live:live:: drawer:drawer:: channels:channels:: model:model:: settings:settings:: usage:usage:: trip:trip:: dark:chat::1 paper:trip:paper: noir:trip:terminal-noir:1 sakura:trip:sakura-card: bamboo:trip:bamboo-celadon: amber:trip:amber-cafe:}"
for lang in ${LANGS:-zh en}; do
  for shot in $SHOTS; do
    IFS=: read -r name scene theme dark <<<"$shot"
    xcrun simctl terminate "$DEVICE" "$ID" 2>/dev/null || true
    xcrun simctl ui "$DEVICE" appearance "$([ -n "$dark" ] && echo dark || echo light)"
    # The app reads this file from its own container.
    printf 'SCENE=%s\nDEMO_LANG=%s\nDEMO_THEME=%s\nDEMO_DARK=%s\n' "$scene" "$lang" "$theme" "$dark" \
      >"$(xcrun simctl get_app_container "$DEVICE" "$ID" data)/Documents/demo.env"
    xcrun simctl launch "$DEVICE" "$ID" >/dev/null
    sleep "${WAIT:-9}"
    xcrun simctl io "$DEVICE" screenshot --type=png "$OUT/$lang-$name.png" >/dev/null 2>&1
    echo "$lang-$name"
  done
done
