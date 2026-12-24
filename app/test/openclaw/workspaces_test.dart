import 'dart:async';

import 'package:claw_go/l10n/l10n.dart';
import 'package:claw_go/openclaw/controller.dart';
import 'package:claw_go/openclaw/home.dart';
import 'package:claw_go/openclaw/notification_host.dart' show taskSnapshot;
import 'package:claw_go/openclaw/workspaces.dart';
import 'package:claw_go/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openclaw_client/openclaw_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';
import 'host_catalog_test.dart' show MemoryStorage, NoSnapshots;

class WorkspaceGateway extends GatewayClient {
  List<String> names = ['Work', 'Research'];
  List<Map<String, dynamic>> rows = [
    {'key': 'a', 'displayName': 'Work chat', 'category': 'Work'},
    {'key': 'b', 'displayName': 'Research chat', 'category': 'Research'},
    {'key': 'c', 'displayName': 'Other chat'},
  ];
  final defaults = <String, Map<String, dynamic>>{};
  final calls = <(String, Map<String, dynamic>)>[];
  Object? failure;
  String? failMethod;
  Completer<void>? renameGate;
  final historyStarted = Completer<void>();
  Completer<dynamic>? historyGate;
  Map<String, dynamic>? creation;
  bool paginated = false;
  Map<String, dynamic>? walletSummary;
  @override
  Future<dynamic> request(String method, [Map<String, dynamic> params = const {}]) async {
    calls.add((method, params));
    if (method == 'plugins.sessionAction') return walletSummary ?? {'ok': true};
    if (method == failMethod) throw failure ?? GatewayException('FORBIDDEN', 'denied');
    switch (method) {
      case 'sessions.list':
        if (paginated && params['offset'] == null) {
          return {'sessions': rows.take(1).toList(), 'hasMore': true, 'nextOffset': 1};
        }
        return {
          'sessions': rows.skip(params['offset'] as int? ?? 0).map(Map<String, dynamic>.of).toList(),
          'hasMore': false,
        };
      case 'sessions.groups.list':
        return {
          'groups': [
            for (var i = 0; i < names.length; i++) {'name': names[i], 'position': i},
          ],
          'sectionOrder': [for (final n in names) 'category:$n'],
        };
      case 'sessions.groups.defaults':
        return {'defaults': defaults.values.toList()};
      case 'sessions.groups.put':
        names = List<String>.from(params['names'] as List);
      case 'sessions.groups.rename':
        await renameGate?.future;
        final old = params['name'], to = params['to'];
        names = names.map((n) => n == old ? to as String : n).toList();
        for (final row in rows) {
          if (row['category'] == old) row['category'] = to;
        }
      case 'sessions.groups.delete':
        names.remove(params['name']);
        for (final row in rows) {
          if (row['category'] == params['name']) row.remove('category');
        }
        defaults.remove(params['name']);
      case 'sessions.groups.update':
        defaults[params['name'] as String] = Map<String, dynamic>.from(params);
      case 'sessions.patch':
        rows.firstWhere((r) => r['key'] == params['key'])['category'] = params['category'];
      case 'sessions.create':
        creation = params;
        rows.add({'key': 'new', if (params['category'] != null) 'category': params['category']});
        return {'sessionKey': 'new'};
      case 'chat.history':
        if (historyGate != null) {
          if (!historyStarted.isCompleted) historyStarted.complete();
          return historyGate!.future;
        }
        return {'messages': []};
    }
    return <String, dynamic>{'ok': true};
  }
}

class WorkspaceController extends ClawController {
  WorkspaceController(WorkspaceGateway client)
    : super(client: client, storage: MemoryStorage(), snapshots: NoSnapshots());
  @override
  Future<void> load() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WorkspaceGateway gateway;
  late WorkspaceController c;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    gateway = WorkspaceGateway()..connected = true;
    c = WorkspaceController(gateway)..address = 'wss://test.example';
    await c.refreshSessions();
  });
  tearDown(() => c.dispose());

  test('agent switch invalidates delayed history and clears live state', () async {
    gateway.historyGate = Completer<dynamic>();
    final loading = c.select('a');
    await gateway.historyStarted.future;
    c.live['old'] = 'old reply';
    c.selectAgent('other');
    gateway.historyGate!.complete({
      'messages': [
        {'role': 'assistant', 'content': 'late'},
      ],
    });
    await loading;
    expect(c.messages, isEmpty);
    expect(c.live, isEmpty);
    expect(c.syncing, isFalse);
    expect(c.sessionKey, isEmpty);
    expect(
      gateway.calls,
      contains(
        predicate<(String, Map<String, dynamic>)>(
          (call) => call.$1 == 'sessions.messages.unsubscribe' && call.$2['key'] == 'a',
        ),
      ),
    );
  });

  test('first send stays with its created chat even if the user opens another chat', () async {
    gateway.historyGate = Completer<dynamic>();
    final first = c.send('first');
    await gateway.historyStarted.future;
    final gate = gateway.historyGate!;
    gateway.historyGate = null;
    await c.select('b');
    gate.complete({'messages': []});
    await first;
    expect(gateway.calls.singleWhere((call) => call.$1 == 'chat.send').$2['sessionKey'], 'new');
    expect(c.sessionKey, 'b');
    expect(c.visibleMessages, isEmpty);
    expect(c.awaitingReply, isFalse);
  });

  test('scope counts all, named and ungrouped without altering current conversation', () {
    c.sessionKey = 'b';
    c.selectGroup('Work');
    expect(c.scopedSessions.single['key'], 'a');
    expect(c.sessionKey, 'b');
    c.selectGroup('');
    expect(c.scopedSessions.single['key'], 'c');
    c.selectGroup(null);
    expect(c.scopedSessions, hasLength(3));
  });
  test('fetches every page rather than treating first 100 as all conversations', () async {
    gateway.paginated = true;
    await c.refreshSessions();
    expect(c.sessions, hasLength(3));
    expect(gateway.calls.any((call) => call.$1 == 'sessions.list' && call.$2['offset'] == 1), true);
  });
  test('add merges fresh catalog and rename/delete preserve member conversations', () async {
    gateway.names.add('External');
    await c.addGroup('New');
    expect(c.sessionGroups, containsAll(['Work', 'Research', 'External', 'New']));
    expect(c.selectedGroup, 'New');
    await c.renameGroup('New', 'Renamed');
    expect(c.selectedGroup, 'Renamed');
    await c.moveSessionGroup('a', 'Renamed');
    expect(c.scopedSessions.single['key'], 'a');
    await c.deleteGroup('Renamed');
    expect(c.sessions, hasLength(3));
    expect(c.sessions.firstWhere((r) => r['key'] == 'a')['category'], isNull);
    expect(c.selectedGroup, isNull);
    expect(gateway.calls.any((call) => call.$1 == 'sessions.delete'), false);
  });
  test('explicit group overrides filter without changing agent', () async {
    c.selectAgent('other');
    c.selectGroup('Work');
    await c.newSession(group: 'Research');
    expect(gateway.creation?['category'], 'Research');
    expect(gateway.creation?['agentId'], 'other');
    expect(c.selectedGroup, isNull);
    c.selectGroup('Work');
    await c.newSession(group: '');
    expect(gateway.creation?.containsKey('category'), false);
  });
  test('activity aggregates running rows without exposing keys or messages', () {
    c.sessions = [
      {'status': 'queued', 'key': 'private'},
      {'hasActiveRun': true, 'key': 'secret', 'message': 'hidden'},
    ];
    expect(taskSnapshot([c]), {'count': 2, 'queued': false, 'title': 'OpenClaw'});
    c.sessions.clear();
    expect(taskSnapshot([c])['count'], 0);
  });
  test('new chat receives selected category and verified directory/worktree defaults', () async {
    gateway.defaults['Work'] = {'name': 'Work', 'cwd': '/projects/work', 'worktree': true};
    c.selectGroup('Work');
    await c.newSession();
    expect(gateway.creation?['category'], 'Work');
    expect(gateway.creation?['cwd'], '/projects/work');
    expect(gateway.creation?['worktree'], true);
    expect(c.sessionKey, 'new');
    c.selectGroup(null);
    await c.newSession();
    expect(gateway.creation?.containsKey('category'), false);
    expect(gateway.creation?.containsKey('cwd'), false);
  });
  test('directory update verifies readback and clearing uses agent default', () async {
    await c.updateGroupDirectory('Work', '/projects/work');
    expect(gateway.defaults['Work']?['cwd'], '/projects/work');
    expect(gateway.defaults['Work']?['worktree'], false);
    await c.updateGroupDirectory('Work', null);
    expect(gateway.defaults['Work']?['cwd'], isNull);
  });
  test('write errors do not fake rename or change membership', () async {
    c.selectGroup('Work');
    gateway.failMethod = 'sessions.groups.rename';
    await c.guard(() => c.renameGroup('Work', 'Lost'));
    expect(c.error, contains('FORBIDDEN'));
    expect(c.sessionGroups, contains('Work'));
    expect(c.selectedGroup, 'Work');
    expect(c.sessions.first['category'], 'Work');
  });
  test('late group write after host removal cannot update local selection', () async {
    c.selectGroup('Work');
    gateway.renameGate = Completer<void>();
    final rename = c.renameGroup('Work', 'Late');
    await c.removeHost();
    gateway.renameGate!.complete();
    await expectLater(rename, throwsStateError);
    expect(c.selectedGroup, isNull);
    expect(c.sessionGroups, isEmpty);
  });
  test('old server keeps category filtering without fake management support', () async {
    gateway.failMethod = 'sessions.groups.list';
    gateway.failure = GatewayException('METHOD_NOT_FOUND', 'unknown method');
    await c.refreshSessions();
    expect(c.groupCatalogSupported, false);
    c.selectGroup('Work');
    expect(c.scopedSessions.single['key'], 'a');
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(402, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
    tester.state<ClawHomeState>(find.byType(ClawHome)).scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();
  }

  test('running projection filters unavailable, inactive, private and hidden rows', () async {
    c.agents = [
      {'id': 'main'},
    ];
    c.sessions = [
      {
        'key': 'agent:main:aa',
        'sessionId': 's1',
        'displayName': 'A',
        'activeRunIds': ['run'],
      },
      {'key': 'agent:main:bb', 'status': 'running'},
      {'key': 'agent:main:subagent:cc', 'label': 'child', 'hasActiveRun': true},
      {'key': 'agent:main:cron:dd', 'label': 'cron', 'status': 'queued'},
      {'key': 'agent:other:ee', 'label': 'unknown', 'hasActiveRun': true},
      {'key': 'f', 'hidden': true, 'hasActiveRun': true},
      {'key': 'g', 'archived': true, 'hasActiveRun': true},
      {'key': 'h', 'incognito': true, 'hasActiveRun': true},
      {'key': 'i', 'status': 'done', '_unread': true},
      {'key': 'j', 'hasActiveRun': false, 'status': 'running'},
    ];
    expect(c.runningSessions, hasLength(4));
    c.setHideChildSessions(true);
    c.setHideAutomationSessions(true);
    c.setHideUnnamedSessions(true);
    expect(c.runningSessions.single['key'], 'agent:main:aa');
    await c.jumpToRunning('agent:main:aa', 'old-id');
    expect(c.sessionKey, isEmpty);
    gateway.connected = false;
    expect(c.runningSessions, isEmpty);
  });

  testWidgets('running shortcut jumps directly across agents and preserves independent drafts', (tester) async {
    const target = 'agent:other:exact';
    c.agents = [
      {'id': 'main', 'name': 'Main'},
      {'id': 'other', 'name': 'Other Agent'},
    ];
    await c.select('a');
    c.selectGroup('Work');
    await pump(tester);
    final state = tester.state<ClawHomeState>(find.byType(ClawHome));
    state.input.text = 'draft A';
    state.attachments.add({'type': 'file', 'fileName': 'draft.txt', 'content': 'YQ=='});
    gateway.rows.first['hasActiveRun'] = true;
    gateway.rows.addAll([
      {'key': 'agent:other:first', 'displayName': 'Not the target'},
      {'key': target, 'sessionId': 'id2', 'displayName': 'Work chat', 'category': 'Research', 'hasActiveRun': true},
    ]);
    await c.refreshSessions();
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
    }

    await settle();
    final section = find.byKey(const ValueKey('gateway-running'));
    expect(find.descendant(of: section, matching: find.text('Work chat')), findsNWidgets(2));
    expect(find.descendant(of: section, matching: find.text('Other Agent')), findsOneWidget);
    expect(find.text('进行中 · 2'), findsOneWidget);
    expect(c.scopedSessions.single['key'], 'a');
    gateway.calls.clear();
    await tester.tap(find.byKey(const ValueKey(('running-chat', target))));
    await settle();
    expect(c.selectedAgent, 'other');
    expect(c.sessionKey, target);
    expect(c.selectedGroup, isNull);
    expect(state.input.text, isEmpty);
    expect(state.attachments, isEmpty);
    expect(gateway.calls.singleWhere((x) => x.$1 == 'chat.history').$2['sessionKey'], target);
    expect(gateway.calls.singleWhere((x) => x.$1 == 'sessions.messages.unsubscribe').$2['key'], 'a');
    expect(gateway.calls.singleWhere((x) => x.$1 == 'sessions.messages.subscribe').$2['key'], target);
    state.input.text = 'draft B';
    c.live['r'] = 'in progress';
    gateway.calls.clear();
    await c.jumpToRunning(target, 'id2');
    expect(gateway.calls, isEmpty);
    expect(c.live['r'], 'in progress');
    await c.jumpToRunning('a', null);
    expect(state.input.text, 'draft A');
    expect(state.attachments.single['fileName'], 'draft.txt');
    await c.jumpToRunning(target, 'id2');
    expect(state.input.text, 'draft B');
    c.address = 'wss://another.example';
    c.changed();
    expect(state.input.text, isEmpty);
    await c.jumpToRunning('a', null);
    expect(state.attachments, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('only a new successful run marks unread, independent of title and host', () async {
    gateway.rows.first.addAll({'status': 'done', 'lastRunId': 'old'});
    c.sessions = [];
    await c.refreshSessions();
    expect(c.unread(c.sessions.first), isFalse);
    gateway.rows.first['lastRunId'] = 'new';
    await c.refreshSessions();
    expect(c.unread(c.sessions.first), isTrue);
    expect(c.completed(c.sessions.first), isTrue);
    final other = WorkspaceController(gateway);
    addTearDown(other.dispose);
    await other.refreshSessions();
    expect(other.unread(other.sessions.first), isFalse);
    c.markRead('a');
    gateway.rows.first['displayName'] = 'renamed';
    await c.refreshSessions();
    expect(c.unread(c.sessions.first), isFalse);
    for (final state in ['running', 'queued', 'failed', 'aborted', 'timeout']) {
      gateway.rows.first['status'] = state;
      await c.refreshSessions();
      expect(c.completed(c.sessions.first), isFalse);
      expect(c.unread(c.sessions.first), isFalse);
    }
  });

  testWidgets('main once, newest ungrouped last, unread clears independently of completion', (tester) async {
    gateway.rows.add({'key': 'agent:main:main', 'displayName': 'Primary'});
    gateway.rows[2].addAll({'updatedAt': 999, 'lastRunId': 'r1', 'status': 'done'});
    await c.refreshSessions();
    await pump(tester);
    expect(find.text('Primary'), findsOneWidget);
    double y(String title) => tester.getCenter(find.text(title)).dy;
    expect(y('Primary'), lessThan(y('Work chat')));
    expect(y('Other chat'), greaterThan(y('Research chat')));
    expect(find.byWidgetPredicate((w) => w is Padding && w.key == const ValueKey('unread')), findsOneWidget);
    expect(find.byKey(const ValueKey('completed')), findsOneWidget);
    await tester.tap(find.text('Other chat'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(c.unread(c.sessions[2]), isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(c.unread(c.sessions[2]), isFalse);
    expect(c.completed(c.sessions[2]), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('display switches live in settings and filter unnamed sessions', (tester) async {
    gateway.rows.addAll([
      {'key': 'agent:main:raw1'},
      {'key': 'agent:main:named', 'displayName': 'Named'},
      {'key': 'agent:main:main'},
    ]);
    await c.refreshSessions();
    await pump(tester);
    expect(find.text('agent:main:raw1'), findsOneWidget);
    expect(find.byKey(const ValueKey('gateway-hide-unnamed')), findsNothing);
    final home = tester.state<ClawHomeState>(find.byType(ClawHome));
    home.closeSidebar();
    home.openSettings();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gateway-hide-unnamed')));
    await tester.pumpAndSettle();
    expect(c.hideUnnamedSessions, isTrue);
    Navigator.of(tester.element(find.byKey(const ValueKey('gateway-hide-unnamed')))).pop();
    await tester.pumpAndSettle();
    tester.state<ClawHomeState>(find.byType(ClawHome)).scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('agent:main:raw1'), findsNothing);
    expect(find.text('agent:main:main'), findsNothing);
    expect(find.text('Named'), findsOneWidget);
    home.openSettings();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gateway-hide-unnamed')));
    await tester.pumpAndSettle();
    expect(c.hideUnnamedSessions, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('child-session switch hides subagent children but not independent chats', (tester) async {
    gateway.rows.addAll([
      {'key': 'agent:main:subagent:child', 'displayName': 'Child', 'spawnedBy': 'agent:main:main', 'spawnDepth': 1},
      {
        'key': 'agent:main:dashboard:spawned',
        'displayName': 'Spawned',
        'spawnedBy': 'agent:main:main',
        'spawnDepth': 1,
      },
      {
        'key': 'agent:main:dashboard:independent',
        'displayName': 'Independent',
        'parentSessionKey': 'agent:main:main',
        'spawnDepth': 0,
      },
    ]);
    await c.refreshSessions();
    await pump(tester);
    expect(find.text('Child'), findsOneWidget);
    final home = tester.state<ClawHomeState>(find.byType(ClawHome));
    home.closeSidebar();
    home.openSettings();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gateway-hide-child')));
    await tester.pumpAndSettle();
    expect(c.hideChildSessions, isTrue);
    Navigator.of(tester.element(find.byKey(const ValueKey('gateway-hide-child')))).pop();
    await tester.pumpAndSettle();
    tester.state<ClawHomeState>(find.byType(ClawHome)).scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('Child'), findsNothing);
    expect(find.text('Spawned'), findsNothing);
    expect(find.text('Independent'), findsOneWidget);
    expect(find.text('Other chat'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('automation sessions hide only with their settings switch', (tester) async {
    gateway.rows.addAll([
      {'key': 'agent:main:cron:auto', 'displayName': 'Automation: daily', 'classification': 'cron'},
      {'key': 'agent:main:dashboard:auto2', 'displayName': 'Auto via', 'createdVia': 'automation'},
      {'key': 'agent:main:dashboard:normal', 'displayName': 'Normal chat', 'classification': 'direct'},
    ]);
    await c.refreshSessions();
    await pump(tester);
    expect(find.text('Automation: daily'), findsOneWidget);
    final home = tester.state<ClawHomeState>(find.byType(ClawHome));
    home.closeSidebar();
    home.openSettings();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gateway-hide-automation')));
    await tester.pumpAndSettle();
    expect(c.hideAutomationSessions, isTrue);
    Navigator.of(tester.element(find.byKey(const ValueKey('gateway-hide-automation')))).pop();
    await tester.pumpAndSettle();
    home.scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('Automation: daily'), findsNothing);
    expect(find.text('Auto via'), findsNothing);
    expect(find.text('Normal chat'), findsOneWidget);
    expect(find.text('Other chat'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('settings shows API wallet quota and opens full usage page', (tester) async {
    gateway.walletSummary = {
      'ok': true,
      'result': {
        'ok': true,
        'providers': [
          {
            'id': 'vankit',
            'label': 'VANKIT API',
            'status': 'ok',
            'balance': 46.024,
            'currency': 'USD',
            'balanceLabel': '剩余额度',
          },
          {'id': 'deepseek', 'label': 'DeepSeek', 'status': 'ok', 'balance': 13.1, 'currency': 'CNY'},
        ],
        'subscriptions': [],
      },
    };
    await pump(tester);
    final home = tester.state<ClawHomeState>(find.byType(ClawHome));
    home.closeSidebar();
    home.openSettings();
    await tester.pumpAndSettle();
    expect(find.text('API 额度'), findsOneWidget);
    expect(find.text('VANKIT API'), findsOneWidget);
    expect(find.textContaining('46.024'), findsOneWidget);
    expect(find.text('DeepSeek'), findsOneWidget);
    await tester.ensureVisible(find.text('模型用量'));
    await tester.tap(find.text('模型用量'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('usage-refresh')), findsOneWidget);
    int reads() => gateway.calls.where((call) => call.$2['pluginId'] == 'api-usage').length;
    expect(reads(), 1);
    gateway.walletSummary = {
      'ok': true,
      'result': {
        'ok': true,
        'providers': [
          {'label': 'Updated', 'status': 'ok', 'balance': 17.92, 'currency': 'USD'},
          {'label': 'Unavailable', 'status': 'error', 'error': 'private-error'},
        ],
      },
    };
    await tester.tap(find.byKey(const ValueKey('usage-refresh')));
    await tester.pumpAndSettle();
    expect(reads(), 2);
    Navigator.of(tester.element(find.byKey(const ValueKey('usage-refresh')))).pop();
    await tester.pumpAndSettle();
    expect(find.textContaining('17.92 USD'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.textContaining('private-error'), findsNothing);
    gateway.connected = false;
    c.changed();
    await tester.pumpAndSettle();
    expect(find.textContaining('17.92 USD'), findsNothing);
    gateway.connected = true;
    c.changed();
    await tester.pumpAndSettle();
    expect(reads(), 3);
    expect(find.textContaining('17.92 USD'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('cancel new chat leaves the group and draft unchanged', (tester) async {
    await pump(tester);
    final home = tester.state<ClawHomeState>(find.byType(ClawHome));
    home.closeSidebar();
    await tester.pumpAndSettle();
    c.selectGroup('Work');
    home.input.text = 'keep draft';
    final pending = home.send();
    await tester.pumpAndSettle();
    expect(find.text('Research'), findsWidgets);
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle();
    await pending;
    expect(home.input.text, 'keep draft');
    expect(c.selectedGroup, 'Work');
    expect(gateway.creation, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('workspace counts and search respect agent and hidden rows', (tester) async {
    gateway.rows.addAll([
      {'key': 'agent:other:main', 'displayName': 'Elsewhere', 'category': 'Work'},
      {'key': 'agent:main:cron:1', 'displayName': 'Scheduled', 'category': 'Work'},
    ]);
    await c.refreshSessions();
    c.setHideAutomationSessions(true);
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('gateway-workspace-switcher')));
    await tester.pumpAndSettle();
    for (final entry in {'all': '3', 'Work': '1'}.entries) {
      final row = find.byKey(ValueKey('gateway-group-${entry.key}'));
      expect(find.descendant(of: row, matching: find.text(entry.value)), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('gateway-group-all')));
    await tester.pumpAndSettle();
    tester.state<ClawHomeState>(find.byType(ClawHome)).searchSessions();
    await tester.pumpAndSettle();
    expect(find.text('Work chat'), findsOneWidget);
    expect(find.text('Elsewhere'), findsNothing);
    expect(find.text('Scheduled'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('all-conversation label opens actual selector with counts and filters drawer', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('gateway-workspace-switcher')));
    await tester.pumpAndSettle();
    expect(find.text('工作区'), findsOneWidget);
    expect(find.byKey(const ValueKey('gateway-group-all')), findsOneWidget);
    expect(find.text('添加工作区'), findsOneWidget);
    expect(find.text('管理工作区'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gateway-group-Work')));
    await tester.pumpAndSettle();
    expect(c.selectedGroup, 'Work');
    expect(find.text('Work chat'), findsOneWidget);
    expect(find.text('Research chat'), findsNothing);
    expect(find.text('Other chat'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('add and manage flow persists names with server and checks selected scope', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('gateway-workspace-switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加工作区'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Mobile');
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(c.sessionGroups, contains('Mobile'));
    expect(c.selectedGroup, 'Mobile');
    await tester.tap(find.byKey(const ValueKey('gateway-workspace-switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('管理工作区'));
    await tester.pumpAndSettle();
    expect(find.byType(GatewayWorkspaceManager), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('long press moves a conversation and sheet shows membership selection', (tester) async {
    await pump(tester);
    await tester.longPress(find.text('Work chat'));
    await tester.pumpAndSettle();
    expect(find.text('将对话移至分组'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gateway-group-Research')));
    await tester.pumpAndSettle();
    expect(c.sessions.firstWhere((s) => s['key'] == 'a')['category'], 'Research');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('management edits server directory and confirms group-only removal', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('gateway-workspace-switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('管理工作区'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('新对话工作目录').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '/projects/work');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(gateway.defaults['Work']?['cwd'], '/projects/work');
    await tester.tap(find.text('移除工作区').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('不会删除目录或文件'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(c.sessionGroups, contains('Work'));
    await tester.tap(find.text('移除工作区').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(c.sessionGroups, isNot(contains('Work')));
    expect(c.sessions, hasLength(3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
