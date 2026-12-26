// The real app on a Gateway that lives in this file, with made-up conversations.
// For screenshots and for looking around without a server:
//
//   flutter run -t demo/main.dart
//
// `Documents/demo.env` (SCENE, DEMO_LANG, DEMO_THEME, DEMO_DARK) picks what opens;
// tooling/screenshots.sh writes it.
import 'dart:async';
import 'dart:io';

import 'package:claw_go/l10n/l10n.dart';
import 'package:claw_go/openclaw/backend_home.dart';
import 'package:claw_go/openclaw/channels.dart';
import 'package:claw_go/openclaw/channels_ui.dart';
import 'package:claw_go/openclaw/controller.dart';
import 'package:claw_go/openclaw/home.dart';
import 'package:claw_go/openclaw/host_catalog.dart';
import 'package:claw_go/openclaw/remote_theme.dart';
import 'package:claw_go/openclaw/usage.dart';
import 'package:claw_go/openclaw/feature_data.dart';
import 'package:claw_go/state/offline_snapshot.dart';
import 'package:claw_go/state/settings_state.dart';
import 'package:claw_go/state/appearance_state.dart';
import 'package:claw_go/themes/theme_pack.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:openclaw_client/openclaw_client.dart';
import 'package:path_provider/path_provider.dart';

final _vars = <String, String>{};
String _env(String name, String or) => _vars[name] ?? or;

Future<void> _readEnv() async {
  final file = File('${(await getApplicationDocumentsDirectory()).path}/demo.env');
  if (!file.existsSync()) return;
  for (final line in file.readAsLinesSync()) {
    final at = line.indexOf('=');
    if (at > 0 && at < line.length - 1) _vars[line.substring(0, at)] = line.substring(at + 1);
  }
}

final scene = _env('SCENE', 'chat');
final zh = _env('DEMO_LANG', 'zh') == 'zh';
final themeId = _env('DEMO_THEME', '');
final dark = _env('DEMO_DARK', '') == '1';
String t(String a, String b) => zh ? a : b;

class DemoStorage extends FlutterSecureStorage {
  DemoStorage(this.values);
  final Map<String, String> values;
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];
  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => value == null ? values.remove(key) : values[key] = value;
  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values.remove(key);
}

class DemoSnapshots extends OfflineSnapshotStore {
  @override
  Future<Map<String, dynamic>?> read(String scope) async => null;
  @override
  Future<void> write(String scope, Map<String, dynamic> snapshot) async {}
}

class DemoGateway extends GatewayClient {
  final _out = StreamController<Map<String, dynamic>>.broadcast();
  bool _up = false;

  @override
  bool get connected => _up;
  @override
  Stream<Map<String, dynamic>> get events => _out.stream;
  @override
  Future<Map<String, dynamic>> connect(String address, String token, DeviceIdentity identity) async {
    _up = true;
    return {};
  }

  @override
  Future<void> disconnect() async => _up = false;

  void emit(String event, Map<String, dynamic> payload) =>
      _out.add({'type': 'event', 'event': event, 'payload': payload});

  static final _now = DateTime.now().millisecondsSinceEpoch;
  static Map<String, dynamic> _s(
    String key,
    String title,
    int minutesAgo, {
    String? group,
    Map<String, dynamic>? more,
  }) => {
    'key': 'agent:main:$key',
    'agentId': 'main',
    'displayName': title,
    'updatedAt': _now - minutesAgo * 60000,
    'category': ?group,
    'modelProvider': 'anthropic',
    'model': 'claude-opus-5-6',
    ...?more,
  };

  late final sessions = [
    _s('main', t('主会话', 'Main chat'), 3, more: {'kind': 'main', 'status': 'done'}),
    _s('trip', t('京都五日行程', 'Five days in Kyoto'), 1, group: t('生活', 'Life'), more: {'status': 'done'}),
    _s('blog', t('博客迁移到 Astro', 'Move the blog to Astro'), 2, group: t('开发', 'Dev'), more: {'hasActiveRun': true}),
    _s(
      'tests',
      t('修复登录重试的竞态', 'Fix the login retry race'),
      9,
      group: t('开发', 'Dev'),
      more: {'_unread': true, 'status': 'done'},
    ),
    _s('bench', t('对比三种缓存策略', 'Compare three cache policies'), 48, group: t('开发', 'Dev')),
    _s('photos', t('整理相册并去重', 'Tidy up and dedupe photos'), 80, group: t('生活', 'Life'), more: {'hasActiveRun': true}),
    _s(
      'budget',
      t('十二月账单分析', 'December budget review'),
      300,
      group: t('生活', 'Life'),
      more: {'status': 'done', '_unread': true},
    ),
    _s('paper', t('读论文：状态空间模型', 'Paper notes: state space models'), 500, group: t('学习', 'Study')),
    _s('piano', t('练琴计划', 'Piano practice plan'), 900, group: t('学习', 'Study'), more: {'status': 'done'}),
  ];

  static Map<String, dynamic> _tool(String id, String name, Map<String, dynamic> args) => {
    'type': 'toolCall',
    'id': id,
    'name': name,
    'arguments': args,
  };
  static Map<String, dynamic> _result(String id, String name, String text) => {
    'role': 'toolResult',
    'toolCallId': id,
    'toolName': name,
    'content': [
      {'type': 'text', 'text': text},
    ],
  };

  late final chat = [
    {'role': 'user', 'content': t('登录偶尔会重试两次，帮我查一下原因并修好', 'Login sometimes retries twice. Find out why and fix it.')},
    {
      'role': 'assistant',
      'content': [
        {
          'type': 'thinking',
          'thinking': t(
            '两次重试说明有两处都在处理 401。先找拦截器，再看刷新令牌的并发控制。',
            'Two retries means two places handle the 401. Look at the interceptor, then at how token refresh is guarded.',
          ),
        },
        _tool('c1', 'grep', {'pattern': 'refreshToken', 'path': 'lib/auth'}),
        _tool('c2', 'read', {'path': 'lib/auth/session.dart'}),
        _tool('c3', 'edit', {
          'path': 'lib/auth/session.dart',
          'old_string': '    await _refresh();\n    return _send(request);',
          'new_string': '    // One refresh for every request that got the 401.\n    await (_refreshing ??= _refresh());\n    return _send(request);',
        }),
        _tool('c4', 'exec', {'command': 'dart test test/auth'}),
      ],
    },
    _result('c1', 'grep', 'lib/auth/session.dart:41\nlib/auth/interceptor.dart:18'),
    _result('c2', 'read', 'class Session { … }'),
    _result('c3', 'edit', 'ok'),
    _result('c4', 'exec', '00:02 +24: All tests passed!'),
    {
      'role': 'assistant',
      'content': t(
        '找到了，**两个请求同时收到 401，各自刷新了一次令牌**。现在它们共用同一次刷新：\n\n'
            '```dart\nawait (_refreshing ??= _refresh());\nreturn _send(request);\n```\n\n'
            '| 场景 | 修复前 | 修复后 |\n|---|---|---|\n| 单个请求过期 | 1 次 | 1 次 |\n| 并发请求过期 | 2 次 | **1 次** |\n\n'
            '- 24 个登录测试全部通过\n- 新增了一条并发用例，防止再犯',
        'Found it. **Two requests got a 401 together and each refreshed the token.** They now share one refresh:\n\n'
            '```dart\nawait (_refreshing ??= _refresh());\nreturn _send(request);\n```\n\n'
            '| Case | Before | After |\n|---|---|---|\n| One request expires | 1 | 1 |\n| Several expire at once | 2 | **1** |\n\n'
            '- All 24 auth tests pass\n- Added a concurrency test so it stays fixed',
      ),
    },
  ];

  late final trip = [
    {'role': 'user', 'content': t('元旦去京都五天，帮我排个不赶的行程', 'Five days in Kyoto over New Year. Plan something unhurried.')},
    {
      'role': 'assistant',
      'content': t(
        '按「每天一个片区」来排，中午前后都留了休息：\n\n'
            '1. **东山**：清水寺早场，傍晚走二年坂\n2. **岚山**：竹林要赶在 8 点前\n3. **伏见**：稻荷大社，下午喝清酒\n4. **宇治**：平等院和抹茶\n5. **市中心**：锦市场买手信\n\n'
            '> 1 月 1 日至 3 日很多小店休息，我把锦市场放在了最后一天。',
        'One district a day, with a slow midday:\n\n'
            '1. **Higashiyama**: Kiyomizu-dera early, Ninenzaka at dusk\n2. **Arashiyama**: the bamboo grove before 8 am\n3. **Fushimi**: Inari shrine, then sake\n4. **Uji**: Byodo-in and matcha\n5. **Downtown**: gifts at Nishiki Market\n\n'
            '> Many small shops close on January 1–3, so Nishiki comes last.',
      ),
    },
  ];

  @override
  Future<dynamic> request(
    String method, [
    Map<String, dynamic> params = const {},
    Duration timeout = const Duration(seconds: 30),
  ]) async {
    switch (method) {
      case 'sessions.list':
        return {'sessions': sessions.map(Map<String, dynamic>.of).toList(), 'hasMore': false};
      case 'sessions.groups.list':
        final names = [t('开发', 'Dev'), t('生活', 'Life'), t('学习', 'Study')];
        return {
          'groups': [
            for (final n in names) {'name': n},
          ],
          'sectionOrder': [for (final n in names) 'category:$n'],
        };
      case 'approval.get':
        throw GatewayException('INVALID_REQUEST', 'approval not found');
      case 'agents.list':
        return {
          'agents': [
            {'id': 'main', 'name': t('小龙虾', 'Lobster')},
            {'id': 'artist', 'name': t('画师', 'Artist')},
          ],
        };
      case 'models.list':
        return {
          'models': [
            for (final (p, m) in [
              ('anthropic', 'claude-opus-5-6'),
              ('anthropic', 'claude-sonnet-5-6'),
              ('deepseek', 'deepseek-flash'),
              ('local', 'qwen-coder'),
            ])
              {'id': m, 'provider': p, 'name': m, 'available': true},
          ],
        };
      case 'chat.history':
        final key = params['sessionKey'] as String;
        return {
          'messages': key.endsWith('tests')
              ? chat
              : key.endsWith('trip')
              ? trip
              : key.endsWith('blog')
              ? blog
              : [],
        };
      case 'plugins.sessionAction':
        if (params['pluginId'] != 'api-usage') return {'ok': false};
        return {
          'ok': true,
          'result': {
            'ok': true,
            'providers': [
              {
                'id': 'deepseek',
                'label': 'DeepSeek',
                'status': 'ok',
                'mode': 'available',
                'balance': 86.4,
                'currency': 'CNY',
              },
              {
                'id': 'router',
                'label': 'OpenRouter',
                'status': 'ok',
                'mode': 'available',
                'balance': 12.75,
                'currency': 'USD',
              },
            ],
            'subscriptions': [
              {
                'label': 'Claude',
                'status': 'ok',
                'plan': 'Max',
                'allowed': true,
                'windows': [
                  {'label': '5h', 'usedPercent': 38, 'resetAt': _now + 7200000},
                  {'label': '7d', 'usedPercent': 61, 'resetAt': _now + 240000000},
                ],
              },
            ],
          },
        };
      case 'sessions.usage':
        return {
          'startDate': '2026-12-18',
          'endDate': '2026-12-24',
          'totals': {
            'totalTokens': 8421000,
            'input': 1204000,
            'output': 417000,
            'cacheRead': 6800000,
            'totalCost': 14.2,
          },
          'aggregates': {
            'byModel': [
              for (final (p, m, n, c) in [
                ('anthropic', 'claude-opus-5-6', 4910000, 11.3),
                ('deepseek', 'deepseek-flash', 2760000, 0.9),
                ('local', 'qwen-coder', 751000, 0.0),
              ])
                {
                  'provider': p,
                  'model': m,
                  'totals': {'totalTokens': n, 'totalCost': c},
                },
            ],
          },
        };
    }
    return <String, dynamic>{'ok': true};
  }

  late final blog = [
    {
      'role': 'user',
      'content': t('把博客从 Hexo 迁移到 Astro，保留原来的链接', 'Move my blog from Hexo to Astro and keep the old URLs'),
    },
    {
      'role': 'assistant',
      'content': t(
        '共 **142 篇文章、3 个独立页面**。计划这样做：\n\n'
            '1. 新建 Astro 项目，迁移文章和图片\n2. 按旧规则生成同样的链接\n3. 逐条核对，确认没有失效链接\n\n'
            '原来的仓库不会改动。可以开始吗？',
        '**142 posts and 3 pages.** The plan:\n\n'
            '1. Create the Astro site, move posts and images\n2. Generate URLs with the old scheme\n3. Check every link against the old sitemap\n\n'
            'The current repo stays untouched. Shall I start?',
      ),
    },
    {'role': 'user', 'content': t('开始吧，做完告诉我', 'Go ahead, tell me when it is done')},
  ];
}

final navigator = GlobalKey<NavigatorState>();
late final DemoGateway gateway;
late final ClawController controller;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _readEnv();
  gateway = DemoGateway();
  final selected = switch (scene) {
    'trip' => 'agent:main:trip',
    'live' => 'agent:main:blog',
    _ => 'agent:main:tests',
  };
  controller = ClawController(
    profileId: 'demo',
    client: gateway,
    storage: DemoStorage({
      'claw.host.demo.address': 'wss://home.example.com',
      'claw.host.demo.token': 'demo',
      'claw.host.demo.channels': '{"wss://home.example.com":{"extra":["wss://edge.example.com"],"mode":"auto"}}',
    }),
    snapshots: DemoSnapshots(),
  )..channelProber = (url) async => ChannelProbe(url.contains('edge') ? 42 : 186, 200);
  final catalog = GatewayHostCatalog(
    storage: DemoStorage({
      'claw.host.catalog.v1': '{"ids":["demo"],"selected":"demo"}',
      'claw.host.demo.address': 'wss://home.example.com',
      'claw.host.demo.token': 'demo',
    }),
    createController: (_) => controller,
  );
  runApp(ProviderScope(child: DemoApp(catalog: catalog)));
  await controller.load();
  while (!controller.connected || controller.busy) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  await controller.select(selected);
  await Future<void>.delayed(const Duration(milliseconds: 600));
  await _open();
  await Future<void>.delayed(const Duration(seconds: 2));
  debugPrint('SCENE_READY $scene');
}

Future<void> _open() async {
  final context = navigator.currentContext!;
  ClawHomeState? home;
  void visit(Element e) {
    if (e is StatefulElement && e.state is ClawHomeState) home = e.state as ClawHomeState;
    if (home == null) e.visitChildren(visit);
  }

  context.visitChildElements(visit);
  switch (scene) {
    case 'drawer':
      home!.scaffoldKey.currentState!.openDrawer();
    case 'agents':
      home!.scaffoldKey.currentState!.openDrawer();
      await Future<void>.delayed(const Duration(seconds: 1));
      Element? field;
      void find(Element e) => e.widget.key == const ValueKey('agent-select') ? field = e : e.visitChildren(find);
      if (!home!.mounted) return;
      home!.context.visitChildElements(find);
      final box = field!.renderObject! as RenderBox;
      final at = box.localToGlobal(box.size.center(Offset.zero));
      GestureBinding.instance
        ..handlePointerEvent(PointerDownEvent(pointer: 99, position: at))
        ..handlePointerEvent(PointerUpEvent(pointer: 99, position: at));
    case 'approve' || 'approve-exec':
      final exec = scene == 'approve-exec', family = exec ? 'exec' : 'openclaw';
      gateway.emit('$family.approval.requested', {
        'id': 'demo',
        'createdAtMs': DemoGateway._now,
        'expiresAtMs': DateTime.now().millisecondsSinceEpoch + 598000,
        'request': {
          'agentId': 'main',
          'sessionKey': 'agent:main:tests',
          'allowedDecisions': ['allow-once', if (exec) 'allow-always', 'deny'],
          'command': 'git push origin main',
          'description': t(
            'set config agents.defaults.model.primary to "claude-opus-5-6"\n\n之后新建的对话会默认使用这个模型。',
            'set config agents.defaults.model.primary to "claude-opus-5-6"\n\nNew chats will use this model by default.',
          ),
        },
      });
    case 'channels':
      if (context.mounted) unawaited(showGatewayChannels(home!.context, controller));
    case 'model':
      unawaited(home!.chooseModel());
    case 'settings':
      home!.openSettings();
    case 'usage':
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => GatewayUsagePage(scope: GatewayFeatureScope(controller))),
        ),
      );
    case 'live':
      const key = 'agent:main:blog', run = 'r1';
      void agent(String stream, Map<String, dynamic> data) =>
          gateway.emit('agent', {'sessionKey': key, 'runId': run, 'stream': stream, 'data': data});
      agent('thinking', {
        'text': t(
          '旧链接是 /2024/03/标题/ 的形式。Astro 默认按文件名生成路由，需要一个动态路由把日期拼回去，再核对站点地图。',
          'The old links look like /2024/03/title/. Astro routes by file name, so a dynamic route has to put the date back, then check the sitemap.',
        ),
      });
      for (final (id, name, args, result) in [
        ('t1', 'exec', {'command': 'npm create astro@latest blog'}, 'done'),
        ('t2', 'read', {'path': '_config.yml'}, 'permalink: :year/:month/:title/'),
        ('t3', 'write', {'path': 'src/pages/[year]/[month]/[slug].astro', 'content': '---\n---'}, 'ok'),
        ('t4', 'exec', {'command': 'node scripts/check-links.mjs'}, null),
      ]) {
        agent('tool', {'phase': 'start', 'toolCallId': id, 'name': name, 'args': args});
        if (result != null) agent('tool', {'phase': 'result', 'toolCallId': id, 'name': name, 'result': result});
      }
  }
}

class DemoApp extends ConsumerStatefulWidget {
  const DemoApp({super.key, required this.catalog});
  final GatewayHostCatalog catalog;
  @override
  ConsumerState<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends ConsumerState<DemoApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(settingsProvider.notifier).setLanguage(zh ? 'zh' : 'en');
      final pack = ThemePack.builtInById(themeId);
      await ref.read(appearanceProvider.notifier).selectThemePack(pack?.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = zh ? AppLocale.zhCN : AppLocale.en;
    AppLocale.use(locale);
    final themes = ref.watch(remoteThemesProvider);
    return MaterialApp(
      navigatorKey: navigator,
      debugShowCheckedModeBanner: false,
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: locale,
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocale.supported,
      home: BackendHome(catalog: widget.catalog),
    );
  }
}
