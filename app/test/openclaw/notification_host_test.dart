import 'dart:async';

import 'package:claw_go/openclaw/controller.dart';
import 'package:claw_go/openclaw/host_catalog.dart';
import 'package:claw_go/openclaw/notification_host.dart';
import 'package:claw_go/openclaw/notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'host_catalog_test.dart' show MemoryStorage, MockGateway, NoSnapshots;

class NoticeGateway extends MockGateway {
  final frames = StreamController<Map<String, dynamic>>.broadcast();
  @override
  Stream<Map<String, dynamic>> get events => frames.stream;
  @override
  Future<void> dispose() async {
    await frames.close();
    await super.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('claw/notifications');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  for (final retire in ['none', 'preference', 'disconnect', 'host', 'reconnect', 'denied']) {
    testWidgets('live lifecycle reaches native bridge; retirement=$retire', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = MemoryStorage();
      final catalog = GatewayHostCatalog(storage: storage);
      final client = NoticeGateway()..connected = true;
      final controller = ClawController(profileId: 'one', storage: storage, client: client, snapshots: NoSnapshots())
        ..address = 'wss://one.example'
        ..token = 'test-only'
        ..sessionKey = 'different-visible-chat'
        ..sessions = [
          {'key': 'finished-chat', 'displayName': 'Fix the login retry'},
        ];
      catalog.controllers['one'] = controller;
      final container = ProviderContainer();
      await container.read(clawNotificationsEnabledProvider.notifier).setEnabled(true);
      final permission = Completer<Map<String, dynamic>>();
      final posts = <Map>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'status') return permission.future;
        if (call.method == 'show') posts.add(call.arguments as Map);
        return null;
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: ClawNotificationHost(catalog: catalog, onTap: (_) async {}, child: const SizedBox()),
        ),
      );
      final frame = <String, dynamic>{
        'event': 'sessions.changed',
        'payload': {
          'sessionKey': 'finished-chat',
          'phase': 'end',
          'runId': 'internal',
          'clientRunId': 'client',
          'session': {'key': 'finished-chat', 'status': 'done', 'lastRunId': 'client'},
        },
      };
      client.frames.add(frame);
      await tester.pump();
      if (retire == 'preference') await container.read(clawNotificationsEnabledProvider.notifier).setEnabled(false);
      if (retire == 'disconnect') client.connected = false;
      if (retire == 'host') catalog.controllers.remove('one');
      if (retire == 'reconnect') await controller.connect(controller.address, controller.token);
      permission.complete({'native': true, 'enabled': retire != 'denied'});
      await tester.pumpAndSettle();
      expect(posts.length, retire == 'none' ? 1 : 0);
      if (retire == 'none') {
        expect(posts.single['target'], {'backend': 'openclaw', 'host': 'one', 'session': 'finished-chat'});
        expect(posts.single['title'], 'Fix the login retry');
        expect(posts.single['body'], '已完成');
        client.frames.add(frame);
        client.frames.add({
          'event': 'chat',
          'payload': {'state': 'final', 'runId': 'client', 'sessionKey': 'finished-chat'},
        });
        await tester.pumpAndSettle();
        expect(posts.length, 1);
      }
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      if (retire == 'host') controller.dispose();
      catalog.dispose();
    });
  }

  testWidgets('a failed run and a waiting approval say so under the chat name', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = MemoryStorage();
    final catalog = GatewayHostCatalog(storage: storage);
    final client = NoticeGateway()..connected = true;
    catalog.controllers['one'] =
        ClawController(profileId: 'one', storage: storage, client: client, snapshots: NoSnapshots())
          ..address = 'wss://one.example'
          ..token = 'test-only'
          ..sessions = [
            {'key': 'chat', 'displayName': 'Nightly build'},
          ];
    final container = ProviderContainer();
    await container.read(clawNotificationsEnabledProvider.notifier).setEnabled(true);
    final posts = <Map>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'status') return {'native': true, 'enabled': true};
      if (call.method == 'show') posts.add(call.arguments as Map);
      return null;
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ClawNotificationHost(catalog: catalog, onTap: (_) async {}, child: const SizedBox()),
      ),
    );
    client.frames.add({
      'event': 'chat',
      'payload': {'state': 'error', 'runId': 'r', 'sessionKey': 'chat'},
    });
    client.frames.add({
      'event': 'exec.approval.requested',
      'payload': {
        'id': 'a',
        'request': {'command': 'secret command', 'sessionKey': 'chat'},
      },
    });
    await tester.pumpAndSettle();
    expect(posts.map((p) => (p['title'], p['body'])), [('Nightly build', '失败，点击查看'), ('Nightly build', '需要你审批')]);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    catalog.dispose();
  });

  test('titles: main chats name their agent, raw keys never show', () {
    final c = ClawController(storage: MemoryStorage(), client: NoticeGateway(), snapshots: NoSnapshots())
      ..agents = [
        {'id': 'main', 'name': 'Lobster'},
        {'id': 'artist', 'name': 'Artist'},
      ]
      ..sessions = [
        {'key': 'agent:artist:main', 'displayName': 'Main chat'},
        {'key': 'agent:main:x', 'displayName': '  Two\n lines '},
        {'key': 'agent:main:raw', 'displayName': 'agent:main:raw'},
      ];
    addTearDown(c.dispose);
    expect(noticeTitle(c, 'agent:artist:main'), 'Artist · Main chat');
    expect(noticeTitle(c, 'agent:main:x'), 'Two lines');
    expect(noticeTitle(c, 'agent:main:raw'), '未命名会话');
    expect(noticeTitle(c, 'agent:main:unknown'), '未命名会话');
    expect(noticeTitle(c, ''), 'Claw-Go');
    c.agents = c.agents.take(1).toList();
    expect(noticeTitle(c, 'agent:artist:main'), 'Main chat');
  });
}
