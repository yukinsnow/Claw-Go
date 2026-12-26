import 'package:claw_go/l10n/l10n.dart';
import 'package:claw_go/openclaw/approvals.dart';
import 'package:claw_go/openclaw/approvals_ui.dart';
import 'package:claw_go/openclaw/controller.dart';
import 'package:claw_go/openclaw/home.dart';
import 'package:claw_go/openclaw/notifications.dart';
import 'package:claw_go/openclaw/remote_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openclaw_client/openclaw_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'host_catalog_test.dart' show MemoryStorage;
import 'relaunch_test.dart' show RelaunchGateway, launch;

Map<String, dynamic> record(String id, {Map<String, dynamic>? request, Duration left = const Duration(minutes: 5)}) => {
  'id': id,
  'createdAtMs': 1,
  'expiresAtMs': DateTime.now().add(left).millisecondsSinceEpoch,
  'request':
      request ?? {'command': 'rm -rf build', 'agentId': 'main', 'sessionKey': 'a', 'allowedDecisions': decisions},
};
const decisions = ['allow-once', 'allow-always', 'deny'];
const system = {
  'title': 'OpenClaw change',
  'description': 'set config ui.seamColor',
  'allowedDecisions': ['allow-once', 'deny'],
};

class ApprovalGateway extends RelaunchGateway {
  final lists = <String, List<Map<String, dynamic>>>{};
  final snapshots = <String, Map<String, dynamic>>{};
  final resolved = <Map<String, dynamic>>[];
  String? recorded;
  bool offline = false;

  /// What the device may have; asking for more fails like the Gateway does.
  bool adminApproved = false;
  bool askedAdmin = false;
  Object? upgrade;

  @override
  Future<Map<String, dynamic>> connect(String address, String token, DeviceIdentity identity) async {
    askedAdmin = admin;
    if (admin && !adminApproved) {
      throw GatewayException('NOT_PAIRED', 'pairing required', {'reason': 'scope-upgrade', 'requestId': 'up1'});
    }
    hello = {
      'auth': {
        'scopes': [...GatewayClient.scopes, if (admin) 'operator.admin'],
      },
    };
    return super.connect(address, token, identity);
  }

  @override
  Future<dynamic> request(String method, [Map<String, dynamic> params = const {}]) async {
    if (method.endsWith('.approval.list')) return lists[method] ?? [];
    if (method == 'approval.get') {
      final shot = snapshots[params['id']];
      return shot == null ? throw GatewayException('INVALID_REQUEST', 'approval not found') : {'approval': shot};
    }
    if (method == 'approval.resolve') {
      if (offline) throw StateError('Gateway not connected');
      resolved.add(params);
      return {
        'applied': recorded == null,
        'approval': {'decision': recorded ?? params['decision']},
      };
    }
    if (method == 'device.scopes.requestUpgrade') return {'requestId': 'up1'};
    if (method == 'device.scopes.waitUpgrade') return upgrade is Map ? upgrade : throw upgrade!;
    return super.request(method, params);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('what is shown', () {
    test('the text is complete and hidden characters are visible', () {
      final long = 'x' * 2000;
      final a = GatewayApproval.parse(ApprovalKind.system, record('1', request: {...system, 'description': long}), {
        'presentation': {'description': 'xxx… [truncated; review full request]', 'allowedDecisions': decisions},
      })!;
      expect(a.text, long);
      expect(approvalText('echo \u202Eevil\u200B'), r'echo \u{202e}evil\u{200b}');
      expect(approvalText('one\ntwo'), 'one\ntwo');
    });

    test('nothing to judge, or not ours to decide, is not offered', () {
      expect(GatewayApproval.parse(ApprovalKind.exec, record('1', request: {'command': ' '})), isNull);
      expect(GatewayApproval.parse(ApprovalKind.exec, {...record('1'), 'canDecide': false}), isNull);
    });

    test('an approval a plugin wants elsewhere can only be denied here', () {
      final a = GatewayApproval.parse(
        ApprovalKind.plugin,
        record(
          '1',
          request: {
            'title': 'Pay',
            'description': 'Pay 5 USD',
            'allowedDecisions': decisions,
            'externalResolution': {
              'label': 'Bank app',
              'decisions': ['allow-once', 'allow-always'],
            },
          },
        ),
      )!;
      expect(a.decisions, ['deny']);
      expect(a.elsewhere, 'Bank app');
    });
  });

  group('inbox', () {
    late ApprovalGateway gateway;
    late ApprovalInbox inbox;
    setUp(() {
      gateway = ApprovalGateway();
      inbox = ApprovalInbox(gateway, () {});
      addTearDown(inbox.dispose);
    });
    void event(String name, Map<String, dynamic> payload) => inbox.consume({'event': name, 'payload': payload});

    test('lists what was open before connecting, of every kind', () async {
      gateway.lists['exec.approval.list'] = [record('e')];
      gateway.lists['openclaw.approval.list'] = [record('s', request: system)];
      await inbox.refresh();
      expect(inbox.open.map((a) => a.kind), unorderedEquals([ApprovalKind.exec, ApprovalKind.system]));
    });

    test('a late list does not bring back a settled request', () async {
      gateway.lists['exec.approval.list'] = [record('e')];
      final listing = inbox.refresh();
      event('exec.approval.resolved', {'id': 'e'});
      await listing;
      expect(inbox.open, isEmpty);
    });

    test('one settled while away disappears, one that arrives meanwhile stays', () async {
      gateway.lists['exec.approval.list'] = [record('old')];
      await inbox.refresh();
      gateway.lists.clear();
      final listing = inbox.refresh();
      event('exec.approval.requested', record('new'));
      await listing;
      await pumpEventQueue();
      expect(inbox.open.map((a) => a.id), ['new']);
    });

    test('expired and already answered requests are not offered', () async {
      event('exec.approval.requested', record('gone', left: const Duration(seconds: -1)));
      gateway.snapshots['done'] = {'status': 'allowed'};
      event('exec.approval.requested', record('done'));
      await pumpEventQueue();
      expect(inbox.open, isEmpty);
    });
  });

  test('a request notifies once, without its content', () {
    final tracker = GatewayNoticeTracker();
    final frame = {
      'event': 'openclaw.approval.requested',
      'payload': record('1', request: {...system, 'sessionKey': 'a'}),
    };
    final notice = tracker.consume(frame)!;
    expect(notice.session, 'a');
    expect(notice.attention, isTrue);
    expect(notice.body, isNot(contains('seamColor')));
    expect(tracker.consume(frame), isNull);
  });

  group('administrator access', () {
    MemoryStorage storage([String? admin]) => MemoryStorage({
      'claw.host.h1.address': 'wss://gw.example.test',
      'claw.host.h1.token': 'secret',
      'claw.host.h1.admin': ?admin,
    });
    String asked([Duration ago = Duration.zero]) => 'asked:${DateTime.now().subtract(ago).millisecondsSinceEpoch}';

    test('is never asked for unless turned on', () async {
      final gateway = ApprovalGateway()..adminApproved = true;
      final c = await launch(storage(), gateway);
      expect(gateway.askedAdmin, isFalse);
      expect(c.admin.granted, isFalse);
    });

    test('approved while connected: reconnects with it and remembers', () async {
      final gateway = ApprovalGateway()..upgrade = {'status': 'approved'}, saved = storage();
      final c = await launch(saved, gateway);
      gateway.adminApproved = true;
      await c.setAdmin(true);
      expect(c.admin.granted, isTrue);
      expect(saved.values['claw.host.h1.admin'], 'on');
      await c.setAdmin(false);
      expect(c.connected, isTrue);
      expect(gateway.askedAdmin, isFalse);
      expect(saved.values.containsKey('claw.host.h1.admin'), isFalse);
    });

    test('turned down: stays connected and forgets', () async {
      final gateway = ApprovalGateway()..upgrade = {'status': 'rejected'}, saved = storage();
      final c = await launch(saved, gateway);
      await c.setAdmin(true);
      expect((c.connected, c.admin.granted, c.admin.waiting), (true, false, false));
      expect(saved.values.containsKey('claw.host.h1.admin'), isFalse);
    });

    test('still waiting after a relaunch: connects without it, then picks up the approval', () async {
      final gateway = ApprovalGateway(), saved = storage(asked());
      final c = await launch(saved, gateway);
      expect((c.connected, c.admin.granted, c.admin.waiting), (true, false, true));
      gateway.adminApproved = true;
      await c.connect(c.address, c.token);
      expect((c.admin.granted, c.admin.waiting), (true, false));
      expect(saved.values['claw.host.h1.admin'], 'on');
    });

    test('an old request is dropped, and access taken back still leaves a connection', () async {
      final stale = ApprovalGateway()..adminApproved = true;
      final a = await launch(storage(asked(const Duration(hours: 2))), stale);
      expect((a.connected, stale.askedAdmin), (true, false));
      final saved = storage('on');
      final b = await launch(saved, ApprovalGateway());
      expect((b.connected, b.admin.granted, b.admin.waiting), (true, false, false));
      expect(saved.values.containsKey('claw.host.h1.admin'), isFalse);
    });
  });

  group('review sheet', () {
    late ApprovalGateway gateway;
    late ClawController c;

    Future<void> pump(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'app_language': 'zh'});
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      gateway = ApprovalGateway();
      c = (await tester.runAsync(
        () => launch(
          MemoryStorage({'claw.host.h1.address': 'wss://gw.example.test', 'claw.host.h1.token': 'secret'}),
          gateway,
        ),
      ))!;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildRemoteDarkTheme(),
            locale: const Locale('zh', 'CN'),
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: AppLocale.supported,
            home: ClawHome(controller: c, ownsController: false),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> ask(WidgetTester tester, String id, {Map<String, dynamic>? request}) async {
      c.approvals.consume({'event': 'exec.approval.requested', 'payload': record(id, request: request)});
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> arm(WidgetTester tester) => tester.pump(ApprovalSheet.armDelay);
    final allow = find.byKey(const ValueKey('approval-allow-once'));
    final deny = find.byKey(const ValueKey('approval-deny'));

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('comes up by itself, ignores a tap already under way, then answers', (tester) async {
      await pump(tester);
      await ask(tester, '1');
      expect(find.text('rm -rf build'), findsOneWidget);
      await tester.tap(allow);
      await tester.pump();
      expect(gateway.resolved, isEmpty);
      await arm(tester);
      await tester.tap(allow);
      await settle(tester);
      expect(gateway.resolved.single, {'id': '1', 'kind': 'exec', 'decision': 'allow-once'});
      expect(find.byType(ApprovalSheet), findsNothing);
      expect(find.byType(ApprovalBanner), findsNothing);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });

    testWidgets('goes through several, and closes when the last is answered elsewhere', (tester) async {
      await pump(tester);
      await ask(tester, '1');
      await ask(tester, '2', request: {'command': 'second', 'allowedDecisions': decisions});
      expect(find.textContaining('还有 1 项'), findsOneWidget);
      await arm(tester);
      await tester.tap(deny);
      await settle(tester);
      expect(gateway.resolved.single['decision'], 'deny');
      expect(find.text('second'), findsOneWidget);
      c.approvals.consume({
        'event': 'exec.approval.resolved',
        'payload': {'id': '2'},
      });
      await settle(tester);
      expect(find.byType(ApprovalSheet), findsNothing);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });

    testWidgets('dismissing decides nothing and leaves a way back', (tester) async {
      await pump(tester);
      await ask(tester, '1');
      Navigator.of(tester.element(find.byType(ApprovalSheet))).pop();
      await settle(tester);
      expect(gateway.resolved, isEmpty);
      expect(find.byType(ApprovalSheet), findsNothing);
      await tester.tap(find.byKey(const ValueKey('gateway-approvals')));
      await settle(tester);
      expect(find.byType(ApprovalSheet), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });

    testWidgets('a failed answer keeps the request, another answer first is said', (tester) async {
      await pump(tester);
      await ask(tester, '1');
      await arm(tester);
      gateway.offline = true;
      await tester.tap(allow);
      await settle(tester);
      expect(find.text('没有提交成功，请重试。'), findsOneWidget);
      gateway
        ..offline = false
        ..recorded = 'deny';
      await tester.tap(allow);
      await settle(tester);
      expect(find.text('这项请求已经在别处处理或已过期。'), findsOneWidget);
      expect(find.byType(ApprovalSheet), findsNothing);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });
  });
}
