import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:claw_go/l10n/l10n.dart';
import 'package:claw_go/openclaw/channels.dart';
import 'package:claw_go/openclaw/channels_ui.dart';
import 'package:claw_go/openclaw/controller.dart';
import 'package:claw_go/openclaw/home.dart';
import 'package:claw_go/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openclaw_client/openclaw_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';
import 'host_catalog_test.dart' show MemoryStorage, NoSnapshots;

class ChannelGateway extends GatewayClient {
  ChannelGateway([this.failures = const {}]);
  final Set<String> failures;
  final attempts = <String>[];
  bool _up = false;

  @override
  bool get connected => _up;
  @override
  set connected(bool value) => _up = value;

  @override
  Future<Map<String, dynamic>> connect(String address, String token, DeviceIdentity identity) async {
    attempts.add(address);
    if (failures.contains(address)) throw const SocketException('unreachable');
    _up = true;
    return {};
  }

  @override
  Future<void> disconnect() async => _up = false;

  @override
  Future<dynamic> request(String method, [Map<String, dynamic> params = const {}]) async {
    return switch (method) {
      'sessions.list' => {'sessions': <dynamic>[]},
      'agents.list' => {'agents': <dynamic>[]},
      'models.list' => {'models': <dynamic>[]},
      _ => <String, dynamic>{'ok': true},
    };
  }
}

Future<void> settleController(ClawController c) async {
  for (var i = 0; i < 200 && (c.busy || !c.connected); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  await pumpEventQueue();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => pairedHosts = parsePairedHosts('gateway.example.com=edge.example.com'));
  tearDown(() => pairedHosts = const {});

  group('channel addresses', () {
    test('normalizes secure routes and only allows plain ws locally', () {
      expect(normalizeChannelAddress(' wss://edge.example.com/ '), 'wss://edge.example.com');
      expect(normalizeChannelAddress('wss://example.test/prefix/'), 'wss://example.test/prefix');
      expect(normalizeChannelAddress('ws://localhost:18789'), 'ws://localhost:18789');
      expect(normalizeChannelAddress('http://example.test'), isNull);
      expect(normalizeChannelAddress('ws://example.test'), isNull);
      expect(normalizeChannelAddress('wss://user:pass@example.test'), isNull);
      expect(normalizeChannelAddress('wss://example.test/?x=1'), isNull);
      expect(normalizeChannelAddress('wss://example.test/#x'), isNull);
    });

    test('claw and edge pair automatically until the user saves a config', () {
      expect(presetChannels('wss://gateway.example.com'), ['wss://edge.example.com']);
      expect(presetChannels('wss://edge.example.com'), ['wss://gateway.example.com']);
      expect(presetChannels('wss://gateway.example.com:8443'), isEmpty);
      expect(presetChannels('wss://other.example'), isEmpty);
      final stored = decodeChannelStore(
        encodeChannelStore({'wss://gateway.example.com': const ChannelConfig(extra: [], mode: 'auto')}),
      );
      expect(stored['wss://gateway.example.com']!.extra, isEmpty);
      expect(decodeChannelStore('not json'), isEmpty);
    });
  });

  group('channel ordering', () {
    test('auto picks the healthy channel with the lowest latency', () async {
      final order = await orderChannelCandidates(
        channels: ['wss://slow', 'wss://fast'],
        mode: 'auto',
        prober: (url) async => url == 'wss://fast' ? const ChannelProbe(30, 200) : const ChannelProbe(220, 200),
        collectWait: const Duration(milliseconds: 20),
        chooseWait: const Duration(milliseconds: 100),
      );
      expect(order, ['wss://fast', 'wss://slow']);
    });

    test('ranks healthy, proxy response, pending, unreachable and server error in tiers', () async {
      final never = Completer<ChannelProbe?>();
      addTearDown(() => never.complete(null));
      final order = await orderChannelCandidates(
        channels: ['wss://pending', 'wss://dead', 'wss://error', 'wss://ok', 'wss://redirect'],
        mode: 'auto',
        prober: (url) async => switch (url) {
          'wss://pending' => never.future,
          'wss://dead' => null,
          'wss://error' => const ChannelProbe(10, 502),
          'wss://ok' => const ChannelProbe(180, 200),
          _ => const ChannelProbe(15, 302),
        },
        collectWait: const Duration(milliseconds: 25),
        chooseWait: const Duration(milliseconds: 60),
      );
      expect(order, ['wss://ok', 'wss://redirect', 'wss://pending', 'wss://dead', 'wss://error']);
    });

    test('wait briefly for other healthy answers, keep pending as fallback, preserve ties', () async {
      final early = Completer<ChannelProbe?>();
      final order = await orderChannelCandidates(
        channels: ['wss://first', 'wss://second', 'wss://tie-a', 'wss://tie-b'],
        mode: 'auto',
        prober: (url) async {
          if (url == 'wss://first') return const ChannelProbe(100, 200);
          if (url == 'wss://second') return early.future;
          return const ChannelProbe(80, 200);
        },
        collectWait: const Duration(milliseconds: 20),
        chooseWait: const Duration(milliseconds: 100),
      );
      // second is still pending when the settle window closes.
      expect(order.first, 'wss://tie-a');
      expect(order.sublist(0, 3), ['wss://tie-a', 'wss://tie-b', 'wss://first']);
      expect(order.last, 'wss://second');
      early.complete(const ChannelProbe(1, 200));
    });

    test('fixed mode puts the chosen channel first without probing', () async {
      var probes = 0;
      final order = await orderChannelCandidates(
        channels: ['wss://main', 'wss://edge'],
        mode: 'wss://edge',
        prober: (_) async {
          probes++;
          return const ChannelProbe(1, 200);
        },
      );
      expect(order, ['wss://edge', 'wss://main']);
      expect(probes, 0);
    });
  });

  group('health probe', () {
    test('requests /healthz without credentials and reports status', () async {
      HttpOverrides.global = null;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      final paths = <String>[];
      final auth = <String?>[];
      server.listen((request) {
        paths.add(request.uri.path);
        auth.add(request.headers.value('authorization'));
        request.response.statusCode = request.uri.path == '/down/healthz' ? 503 : 200;
        request.response.close();
      });
      final base = 'ws://127.0.0.1:${server.port}';
      final ok = await probeGatewayChannel(base);
      expect(ok?.status, 200);
      expect(ok!.ms, greaterThanOrEqualTo(0));
      expect(paths.last, '/healthz');
      final prefixed = await probeGatewayChannel('$base/prefix');
      expect(prefixed?.status, 200);
      expect(paths.last, '/prefix/healthz');
      final down = await probeGatewayChannel('$base/down');
      expect(down?.status, 503);
      expect(auth.every((value) => value == null), isTrue);
    });

    test('an unreachable port returns null', () async {
      HttpOverrides.global = null;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      await server.close();
      expect(await probeGatewayChannel('ws://127.0.0.1:$port', timeout: const Duration(milliseconds: 500)), isNull);
    });
  });

  group('controller channels', () {
    Map<String, String> hostStorage({String? channels}) => {
      'claw.host.h1.address': 'wss://gateway.example.com',
      'claw.host.h1.token': 'secret',
      'claw.host.h1.channels':
          channels ??
          jsonEncode({
            'wss://gateway.example.com': {
              'extra': ['wss://edge.example.com'],
              'mode': 'auto',
            },
          }),
    };

    test('probes at connect, falls back after a dead route, keeps identity on main', () async {
      final storage = MemoryStorage(hostStorage());
      final gateway = ChannelGateway({'wss://edge.example.com'});
      final c = ClawController(profileId: 'h1', client: gateway, storage: storage, snapshots: NoSnapshots());
      addTearDown(c.dispose);
      c.channelProber = (url) async =>
          url.contains('edge') ? const ChannelProbe(35, 200) : const ChannelProbe(140, 200);
      await c.load();
      await settleController(c);
      expect(gateway.attempts, ['wss://edge.example.com', 'wss://gateway.example.com']);
      expect(c.connected, isTrue);
      expect(c.address, 'wss://gateway.example.com');
      expect(c.transportAddress, 'wss://gateway.example.com');
      expect(c.connectedChannel, 'wss://gateway.example.com');
      expect(c.activeChannel, 'wss://gateway.example.com');
      expect(storage.values.keys.any((k) => k.endsWith('.identity')), isTrue);
      expect(storage.values['claw.host.h1.address'], 'wss://gateway.example.com');
    });

    test('pairs claw with edge automatically when no config was saved', () async {
      final storage = MemoryStorage(hostStorage(channels: ''));
      final gateway = ChannelGateway();
      final c = ClawController(profileId: 'h1', client: gateway, storage: storage, snapshots: NoSnapshots());
      addTearDown(c.dispose);
      c.channelProber = (url) async =>
          url.contains('edge') ? const ChannelProbe(20, 200) : const ChannelProbe(110, 200);
      await c.load();
      await settleController(c);
      expect(c.channelCandidates, ['wss://gateway.example.com', 'wss://edge.example.com']);
      expect(c.connectedChannel, 'wss://edge.example.com');
      expect(c.transportAddress, 'wss://edge.example.com');
      expect(c.address, 'wss://gateway.example.com');
    });

    test('fixed mode chooses that route first; SSH only uses the main address', () async {
      final storage = MemoryStorage(
        hostStorage(
          channels: jsonEncode({
            'wss://gateway.example.com': {
              'extra': ['wss://edge.example.com'],
              'mode': 'wss://gateway.example.com',
            },
          }),
        ),
      );
      final gateway = ChannelGateway();
      final c = ClawController(profileId: 'h1', client: gateway, storage: storage, snapshots: NoSnapshots());
      addTearDown(c.dispose);
      c.channelProber = (url) async =>
          url.contains('edge') ? const ChannelProbe(10, 200) : const ChannelProbe(200, 200);
      await c.load();
      await settleController(c);
      expect(gateway.attempts, ['wss://gateway.example.com']);
      await c.probeChannels();
      expect(c.channelProbes['wss://edge.example.com']?.ms, 10);
      c.sshId = 'tunnel';
      expect(c.channelCandidates, ['wss://gateway.example.com']);
    });

    test('adds, validates, persists and removes channels; removes with host', () async {
      final storage = MemoryStorage({'claw.host.h1.address': 'wss://gw.example.test', 'claw.host.h1.token': ''});
      final c = ClawController(profileId: 'h1', client: ChannelGateway(), storage: storage, snapshots: NoSnapshots());
      addTearDown(c.dispose);
      await c.load();
      expect(c.channelCandidates, ['wss://gw.example.test']);
      expect(c.addChannel('https://gw.example.test'), ChannelEditResult.invalid);
      expect(c.addChannel('wss://gw.example.test'), ChannelEditResult.duplicate);
      expect(c.addChannel('wss://backup.example.test'), ChannelEditResult.ok);
      expect(c.addChannel('wss://backup.example.test'), ChannelEditResult.duplicate);
      await pumpEventQueue();
      expect(c.channelCandidates, ['wss://gw.example.test', 'wss://backup.example.test']);
      c.setChannelMode('wss://backup.example.test');
      await pumpEventQueue();
      c.removeChannel('wss://backup.example.test');
      await pumpEventQueue();
      expect(c.channelMode, 'auto');
      c.addChannel('wss://backup.example.test');
      await pumpEventQueue();
      final second = ClawController(
        profileId: 'h1',
        client: ChannelGateway(),
        storage: storage,
        snapshots: NoSnapshots(),
      );
      addTearDown(second.dispose);
      await second.load();
      expect(second.channelCandidates, ['wss://gw.example.test', 'wss://backup.example.test']);
      await c.removeHost();
      expect(storage.values.containsKey('claw.host.h1.channels'), isFalse);
    });
  });

  testWidgets('connection dialog opens the access channel sheet', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final storage = MemoryStorage({
      'claw.host.h1.address': 'wss://gateway.example.com',
      'claw.host.h1.token': '',
      'claw.host.h1.channels': jsonEncode({
        'wss://gateway.example.com': {
          'extra': ['wss://edge.example.com'],
          'mode': 'auto',
        },
      }),
    });
    final c = ClawController(profileId: 'h1', client: ChannelGateway(), storage: storage, snapshots: NoSnapshots());
    addTearDown(c.dispose);
    c.channelProber = (url) async => url.contains('edge') ? const ChannelProbe(65, 200) : const ChannelProbe(20, 200);
    await c.load();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: withTestFonts(buildDarkTheme()),
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocale.supported,
          localizationsDelegates: L10n.localizationsDelegates,
          home: ClawHome(controller: c, ownsController: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final state = tester.state<ClawHomeState>(find.byType(ClawHome));
    unawaited(state.settings());
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('gateway-channels-button'));
    expect(button, findsOneWidget);
    expect(find.text('2 个通道 · 按延迟自动选择'), findsOneWidget);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('channel-row-wss://edge.example.com')), findsOneWidget);
    expect(find.text('65 ms'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('channels sheet shows routes and latency, adds and removes backups', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final storage = MemoryStorage({
      'claw.host.h1.address': 'wss://gateway.example.com',
      'claw.host.h1.token': '',
      'claw.host.h1.channels': jsonEncode({
        'wss://gateway.example.com': {
          'extra': ['wss://edge.example.com'],
          'mode': 'auto',
        },
      }),
    });
    final c = ClawController(profileId: 'h1', client: ChannelGateway(), storage: storage, snapshots: NoSnapshots());
    addTearDown(c.dispose);
    c.channelProber = (url) async => url.contains('edge') ? const ChannelProbe(65, 200) : const ChannelProbe(20, 200);
    await c.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: withTestFonts(buildDarkTheme()),
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocale.supported,
        localizationsDelegates: L10n.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => showGatewayChannels(context, c), child: const Text('open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('访问通道'), findsOneWidget);
    expect(find.text('wss://gateway.example.com'), findsOneWidget);
    expect(find.text('wss://edge.example.com'), findsOneWidget);
    expect(find.text('主地址'), findsOneWidget);
    expect(find.text('备用通道'), findsOneWidget);
    expect(find.text('20 ms'), findsOneWidget);
    expect(find.text('65 ms'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('channel-add-input')), 'wss://extra.example');
    await tester.tap(find.byKey(const ValueKey('channel-add-button')));
    await tester.pumpAndSettle();
    expect(find.text('wss://extra.example'), findsOneWidget);
    expect(find.text('3 个通道 · 按延迟自动选择'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('channel-add-input')), 'http://bad.example');
    await tester.tap(find.byKey(const ValueKey('channel-add-button')));
    await tester.pumpAndSettle();
    expect(find.text('请填写有效的 wss:// 地址（本机可用 ws://）。'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('channel-remove-wss://extra.example')));
    await tester.pumpAndSettle();
    expect(find.text('wss://extra.example'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('paired hosts parse both ways and ignore malformed entries', () {
    expect(parsePairedHosts(''), isEmpty);
    expect(parsePairedHosts('a.example=b.example, broken,=x,c.example=c.example'), {
      'a.example': 'b.example',
      'b.example': 'a.example',
    });
    pairedHosts = const {};
    expect(presetChannels('wss://gateway.example.com'), isEmpty);
  });
}
