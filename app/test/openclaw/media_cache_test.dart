import 'dart:convert';
import 'dart:io';

import 'package:claw_go/l10n/l10n.dart';
import 'package:claw_go/openclaw/images.dart';
import 'package:claw_go/openclaw/media_cache.dart';
import 'package:claw_go/openclaw/media_cache_page.dart';
import 'package:claw_go/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openclaw_client/openclaw_client.dart';

import '../support/test_fonts.dart';

const _png = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aD1sAAAAASUVORK5CYII=';

class _ArtifactGateway extends GatewayClient {
  int downloads = 0;
  @override
  Future<dynamic> request(String method, [Map<String, dynamic> params = const {}]) async {
    if (method == 'artifacts.download') {
      downloads++;
      return {'encoding': 'base64', 'data': _png};
    }
    return super.request(method, params);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late GatewayMediaCache original;

  setUp(() async {
    original = GatewayMediaCache.instance;
    temp = await Directory.systemTemp.createTemp('claw-cache-test-');
    GatewayMediaCache.instance = GatewayMediaCache(directory: () async => temp);
  });

  tearDown(() async {
    GatewayMediaCache.instance = original;
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('cache persists bytes, metadata and survives a new instance; removes and clears', () async {
    final cache = GatewayMediaCache.instance;
    final id = gatewayCacheId(['image', 'a']);
    expect(await cache.lookup(id), isNull);
    await cache.putBytes(id: id, name: 'photo.png', mime: 'image/png', bytes: [1, 2, 3]);
    final hit = await cache.lookup(id);
    expect(hit, isNotNull);
    expect(hit!.file.path, endsWith('$id.png'));
    expect(await hit.file.readAsBytes(), [1, 2, 3]);
    expect(hit.kind, 'image');
    // A fresh instance reads the same index from disk (an app relaunch).
    final second = GatewayMediaCache(directory: () async => temp);
    expect((await second.lookup(id))!.name, 'photo.png');
    expect((await second.list()).single.bytes, 3);
    await second.remove(id);
    expect(await second.list(), isEmpty);
    await cache.putBytes(id: id, name: 'a.mp4', mime: 'video/mp4', bytes: [4, 5]);
    await cache.putBytes(id: 'second', name: 'voice.mp3', mime: 'audio/mpeg', bytes: [6]);
    expect((await cache.list()).map((e) => e.kind).toSet(), {'video', 'audio'});
    await cache.clear();
    expect(await cache.list(), isEmpty);
    expect(temp.listSync(), isEmpty);
  });

  test('cache trims the oldest entry when the size limit is exceeded', () async {
    final cache = GatewayMediaCache(directory: () async => temp, maxBytes: 8);
    await cache.putBytes(id: 'old', name: 'old.png', mime: 'image/png', bytes: List.filled(6, 1));
    await Future<void>.delayed(const Duration(milliseconds: 3));
    await cache.putBytes(id: 'new', name: 'new.png', mime: 'image/png', bytes: List.filled(6, 2));
    final entries = await cache.list();
    expect(entries.map((e) => e.id), ['new']);
    expect(File('${temp.path}/old.png').existsSync(), isFalse);
  });

  test('images served from the Gateway are cached and not downloaded twice', () async {
    HttpOverrides.global = null;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var requests = 0;
    String? auth;
    server.listen((request) async {
      requests++;
      auth = request.headers.value(HttpHeaders.authorizationHeader);
      request.response.headers.contentType = ContentType('image', 'png');
      request.response.add(base64Decode(_png));
      await request.response.close();
    });
    final client = GatewayClient();
    addTearDown(client.dispose);
    final address = 'ws://127.0.0.1:${server.port}';
    final first = await loadGatewayImage({'url': '/photo.png'}, client, 'chat', address: address, token: 'secret');
    expect(first, isA<MemoryImage>());
    expect(requests, 1);
    expect(auth, 'Bearer secret');
    final second = await loadGatewayImage({'url': '/photo.png'}, client, 'chat', address: address, token: 'secret');
    expect(second, isA<FileImage>());
    expect(requests, 1);
    expect((await GatewayMediaCache.instance.list()).single.kind, 'image');
  });

  test('artifact images are served from cache before asking Gateway for a download', () async {
    final client = _ArtifactGateway();
    addTearDown(client.dispose);
    final block = {'artifactId': 'artifact_test_1', 'fileName': 'pic.png'};
    final first = await loadGatewayImage(block, client, 'chat', address: 'wss://gw.example.test');
    expect(first, isA<MemoryImage>());
    expect(client.downloads, 1);
    final second = await loadGatewayImage(block, client, 'chat', address: 'wss://gw.example.test');
    expect(second, isA<FileImage>());
    expect(client.downloads, 1);
  });

  testWidgets('cache page lists media by type, opens files natively and clears', (tester) async {
    final cache = GatewayMediaCache.instance;
    await tester.runAsync(() async {
      await cache.putBytes(id: 'img', name: 'photo.png', mime: 'image/png', bytes: base64Decode(_png));
      await cache.putBytes(id: 'vid', name: 'clip.mp4', mime: 'video/mp4', bytes: [0, 1, 2, 3]);
      await cache.putBytes(id: 'aud', name: 'voice.mp3', mime: 'audio/mpeg', bytes: [0, 1]);
    });
    final calls = <MethodCall>[];
    const channel = MethodChannel('claw/files');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
    );
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> waitUntil(bool Function() ready) async {
      for (var i = 0; i < 100 && !ready(); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump();
      }
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: withTestFonts(buildDarkTheme()),
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocale.supported,
        localizationsDelegates: L10n.localizationsDelegates,
        home: const GatewayMediaCachePage(),
      ),
    );
    await tester.pump();
    await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('3 个文件'), findsOneWidget);
    expect(find.byKey(const ValueKey('cache-image-img')), findsOneWidget);
    expect(find.byKey(const ValueKey('cache-file-vid')), findsOneWidget);
    expect(find.byKey(const ValueKey('cache-file-aud')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cache-filter-video')));
    await tester.pump();
    expect(find.byKey(const ValueKey('cache-image-img')), findsNothing);
    expect(find.byKey(const ValueKey('cache-file-vid')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cache-file-vid')));
    await tester.pump();
    expect(calls.single.method, 'open');
    expect(calls.single.arguments['name'], 'clip.mp4');
    await tester.tap(find.byKey(const ValueKey('cache-delete-vid')));
    await waitUntil(() => find.byKey(const ValueKey('cache-file-vid')).evaluate().isEmpty);
    await tester.pump();
    expect(find.byKey(const ValueKey('cache-file-vid')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('cache-filter-all')));
    await tester.pump();
    expect(find.byKey(const ValueKey('cache-image-img')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cache-clear')));
    await tester.pumpAndSettle();
    expect(find.text('清空媒体缓存？'), findsOneWidget);
    await tester.tap(find.text('清空'));
    await waitUntil(() => find.textContaining('0 个文件').evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('0 个文件'), findsOneWidget);
    expect(find.text('还没有缓存文件'), findsOneWidget);
    expect(await tester.runAsync(cache.list), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
