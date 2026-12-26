<p align="center"><img src="app/ios/Runner/Assets.xcassets/AppIcon.appiconset/icon.png" width="112" alt="Claw-Go"></p>
<h1 align="center">Claw-Go</h1>
<p align="center">An iOS and Android client for your own <a href="https://github.com/openclaw/openclaw">OpenClaw</a> Gateway.</p>
<p align="center"><a href="README.md">中文</a> · English</p>

> Based on [DSH Go](https://github.com/ccch1mneyyy/dsh-Go) 1.9.0 by ccch1mneyyy (AGPL-3.0), with modifications. Most of the chat interface and themes come from DSH Go; Claw-Go removes the DSH engine and adds the OpenClaw connection, conversations, multiple routes and caching. This is a community project, not an official OpenClaw or DSH Go app.

<p>
<img src="docs/images/en-1-cover.png" width="32%" alt="OpenClaw, in your pocket">
<img src="docs/images/en-2-live.png" width="32%" alt="Watch it work, step by step">
<img src="docs/images/en-3-drawer.png" width="32%" alt="Busy agents, one glance">
</p>
<p>
<img src="docs/images/en-4-channels.png" width="32%" alt="Two routes, always the faster">
<img src="docs/images/en-5-themes.png" width="32%" alt="Six looks, pick yours">
<img src="docs/images/en-6-usage.png" width="32%" alt="Know what is left before you start">
</p>

## Features

- **Watch it work**: thinking, tool calls and code edits appear live. Queue a message, steer the run or interrupt it.
- **Approve from your phone**: when a command, a plugin action or a change to OpenClaw needs your say, the app shows it in full for you to allow or deny.
- **Several routes, fastest first**: give one Gateway several addresses. Claw-Go measures them together before connecting, uses the fastest and moves to the next if one fails.
- **Many conversations**: sorted by agent and group, with running, unread and done marked. Reopening the app returns to the last one.
- **Multiple hosts and SSH**: save several Gateways, or reach one that only listens locally through an SSH tunnel.
- **Progress without opening the app**: on the Lock Screen and in the Dynamic Island on iOS 16.2 or later, and as an ongoing notification on Android.
- **Images and files**: send images, videos and files. What you receive is cached on the device to preview, save or clear.
- **Readable offline**: recent conversations are kept encrypted on the device.
- **Quota and usage**: usage by model. API balances and subscription windows need a matching usage plugin on the Gateway.
- **Looks**: the default style plus five themes, dark mode, and an interface in English and Chinese.

## Install

You need an OpenClaw Gateway you can reach. Claw-Go is not in the app stores.

- **Android 10 or later**: install the `arm64-v8a` APK, or `armeabi-v7a` on very old 32-bit phones.
- **iOS 15 or later**: the IPA is unsigned; sign it with your own certificate. Keep `PlugIns/ClawLive.appex` and sign it too, or the Live Activity will not work.

### Connect to a Gateway

1. Open the app and tap **Connect OpenClaw**.
2. Enter the Gateway address and token. Remote addresses must use `wss://`; `ws://` is only for this device or an SSH tunnel.
3. On the first connection, approve the device in OpenClaw, then connect again.

To add a backup route, open **Access channels** in the connection settings. Only add addresses you trust that reach the same Gateway: connecting sends this device's credentials to the chosen channel.

### Changing OpenClaw itself

To let an agent change OpenClaw’s settings or plugins, or restart the Gateway, from your phone, turn on **Administrator access** under Settings › Access, then approve the device once under **Devices** in the web console. It is off by default: with it on, this phone can do as much as the web console.

## Build it yourself

You need Flutter 3.47.9. Android builds also need JDK 17 or later and the Android SDK; iOS builds need macOS and Xcode 26 or later.

```bash
git clone https://github.com/yukinsnow/Claw-Go.git
cd Claw-Go
tooling/build-apk.sh          # writes build/Claw-Go-<version>-<abi>.apk
tooling/build-ipa.sh          # writes build/Claw-Go-<version>-unsigned.ipa (macOS only)
```

APKs are signed with the debug key by default. To use your own, put the keystore and a `key.properties` in `app/android/`; the note at the top of `app/android/app/build.gradle.kts` lists its fields. Neither file is ever committed.

To run the iOS app on your own phone, open `app/ios/Runner.xcworkspace` in Xcode, choose your team for `Runner` and `ClawLive`, and change the bundle IDs to your own (the `ClawLive` ID must start with the `Runner` ID).

No Gateway yet? Demo mode shows the interface with made-up data:

```bash
cd app && flutter run -t demo/main.dart
```

### Tests

```bash
cd app
flutter analyze
CLAW_TEST_FONT_DIR=/path/to/noto-cjk flutter test
```

The interface tests need Noto Sans CJK (the Light, Regular and Bold `.ttc` files).

## Privacy

- The app connects straight to the address you enter. There is no relay server and no analytics.
- Tokens, SSH passwords and private keys stay in the system's secure storage (the iOS keychain, the Android Keystore). The Android app opts out of system backups.
- Latency checks only request `/healthz` and never send the token.
- Web images in replies load from the site that hosts them. Previewing a Mermaid chart downloads its renderer from a public CDN.

## Known limits

- There is no push service. Once the system suspends the app, notifications and task progress may stop updating until you open it again.

## License

[AGPL-3.0](LICENSE). If you distribute a modified version, or offer one as a network service, you must publish its source under the same license.

Claw-Go is based on [DSH Go](https://github.com/ccch1mneyyy/dsh-Go), copyright ccch1mneyyy and its contributors. The upstream whale characters and brand art are not covered by the AGPL and are not included here. For other third-party code, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
