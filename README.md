<p align="center"><img src="app/ios/Runner/Assets.xcassets/AppIcon.appiconset/icon.png" width="112" alt="Claw-Go"></p>
<h1 align="center">Claw-Go</h1>
<p align="center">iOS 和 Android 客户端，连接你自己的 <a href="https://github.com/openclaw/openclaw">OpenClaw</a> Gateway。</p>
<p align="center">中文 · <a href="README.en.md">English</a></p>

> 基于 [DSH Go](https://github.com/ccch1mneyyy/dsh-Go) 1.9.0 修改（作者 ccch1mneyyy，AGPL-3.0）。聊天界面和主题大部分沿用 DSH Go；Claw-Go 去掉了 DSH 引擎，新写了 OpenClaw 连接、会话、多线路和缓存。这是社区项目，不是 OpenClaw 或 DSH Go 的官方应用。

<p>
<img src="docs/images/zh-1-cover.png" width="32%" alt="把 OpenClaw 装进口袋">
<img src="docs/images/zh-2-live.png" width="32%" alt="它在做什么，一步步看得见">
<img src="docs/images/zh-3-drawer.png" width="32%" alt="几件事同时跑，一眼看清进度">
</p>
<p>
<img src="docs/images/zh-4-channels.png" width="32%" alt="两条线路，自动走快的那条">
<img src="docs/images/zh-5-themes.png" width="32%" alt="六种皮肤，挑一个顺眼的">
<img src="docs/images/zh-6-usage.png" width="32%" alt="额度还剩多少，打开就知道">
</p>

## 能做什么

- **看着它干活**：思考、工具调用、代码改动实时显示。可以排队、插话或打断。
- **在手机上审批**：命令、插件操作或 OpenClaw 设置需要你点头时，App 会弹出完整内容，同意或拒绝都行。
- **多条线路自动选路**：给同一台 Gateway 配多个地址，连接前并发测延迟，走最快的；连不上就换下一条。
- **管理多个会话**：按 Agent 和分组整理，标出进行中、未读和已完成；重开 App 回到上次的会话。
- **多主机与 SSH**：保存多台 Gateway，也能通过 SSH 隧道连接只监听本机的 Gateway。
- **任务进度不用开 App**：iOS 显示在锁屏和灵动岛（16.2 及以上），Android 显示为常驻通知。
- **图片和文件**：发送图片、视频和文件；收到的内容缓存在本机，可以预览、保存和清理。
- **断网可看**：最近的会话加密保存在本机，没网也能翻。
- **额度与用量**：查看各模型用量。API 余额和订阅窗口需要 Gateway 装有对应的用量插件。
- **外观**：默认样式加五套主题，支持深色模式，界面有中文和英文。

## 安装

需要一台你能访问的 OpenClaw Gateway。目前没有上架应用商店。

- **Android 10 或更高版本**：安装 `arm64-v8a` 的 APK；很老的 32 位手机用 `armeabi-v7a`。
- **iOS 15 或更高版本**：IPA 未签名，要用自己的证书签名后安装。重签时请保留并一起签名 `PlugIns/ClawLive.appex`，否则锁屏实时动态不可用。

### 连接 Gateway

1. 打开 App，点「连接 OpenClaw」。
2. 填写 Gateway 地址和令牌。外部地址必须是 `wss://`；`ws://` 只能用于本机或 SSH 隧道。
3. 首次连接时，在 OpenClaw 里批准这台设备，然后重新连接。

要添加备用线路，在连接设置里打开「访问通道」。只添加指向同一台 Gateway 的可信地址，因为连接时会把本机的设备凭据发给所选通道。

### 修改 OpenClaw 本身

要在手机上让 Agent 修改 OpenClaw 的配置、插件或重启网关，先在「设置 → 权限」打开「管理员权限」，再到网页控制台的「设备」页批准一次。默认关闭；开启后，这台手机的权限和网页控制台一样大，请自行权衡。

## 自己编译

需要 Flutter 3.47.9。编译 Android 版还要 JDK 17 或更高版本和 Android SDK；编译 iOS 版要 macOS 和 Xcode 26 或更高版本。

```bash
git clone https://github.com/yukinsnow/Claw-Go.git
cd Claw-Go
tooling/build-apk.sh          # 生成 build/Claw-Go-<版本>-<架构>.apk
tooling/build-ipa.sh          # 生成 build/Claw-Go-<版本>-unsigned.ipa（仅 macOS）
```

APK 默认用调试密钥签名。要用自己的密钥，把 keystore 和 `key.properties` 放进 `app/android/`，内容见 `app/android/app/build.gradle.kts` 开头的说明；这两个文件不会被提交。

把 iOS 版直接装到自己的手机：用 Xcode 打开 `app/ios/Runner.xcworkspace`，给 `Runner` 和 `ClawLive` 选择你的开发团队，并把 Bundle ID 改成你自己的（`ClawLive` 的 ID 必须以 `Runner` 的 ID 开头）。

没有 Gateway 也可以先看看界面，演示模式使用虚构数据：

```bash
cd app && flutter run -t demo/main.dart
```

### 测试

```bash
cd app
flutter analyze
CLAW_TEST_FONT_DIR=/path/to/noto-cjk flutter test
```

界面测试需要 Noto Sans CJK 字体（Light、Regular、Bold 三个 `.ttc` 文件）。

## 隐私

- App 直接连接你填写的地址，没有中转服务器，也没有统计代码。
- 令牌、SSH 密码和私钥保存在系统的安全存储里（iOS 钥匙串、Android Keystore），Android 版不参与系统备份。
- 测延迟时只请求 `/healthz`，不发送令牌。
- 回复里的网络图片会从图片所在的网站加载；预览 Mermaid 图表时会从公共 CDN 下载渲染脚本。

## 已知限制

- 没有推送服务。App 被系统挂起后，通知和任务进度可能停止更新，重新打开后恢复。

## 许可证

[AGPL-3.0](LICENSE)。如果你分发修改版，或把修改版作为网络服务提供，需要按同样的许可证公开源码。

Claw-Go 基于 [DSH Go](https://github.com/ccch1mneyyy/dsh-Go)，原作品版权归 ccch1mneyyy 及其贡献者所有。上游的鲸鱼形象和品牌素材不在 AGPL 授权范围内，本仓库没有包含。其他第三方代码见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
