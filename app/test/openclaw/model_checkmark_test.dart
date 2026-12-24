import 'package:claw_go/openclaw/home.dart';
import 'package:claw_go/openclaw/thinking.dart';
import 'package:claw_go/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'send_test.dart' show SlowGateway, UiController, home;

class ModelGateway extends SlowGateway {
  bool rejectModel = false, online = true, ignore = false;
  @override
  bool get connected => online;
  String? effort;
  int reads = 0;
  final patches = <Map<String, dynamic>>[];
  Map<String, dynamic> get row => {
    'key': 'a',
    'model': current,
    'thinkingLevels': [
      {'id': 'low', 'label': 'on'},
      {'id': 'off'},
    ],
    'thinkingDefault': 'off',
    if (effort != null) 'thinkingLevel': effort,
  };
  String current = 'one/shared';
  String? patched;
  @override
  Future<dynamic> request(String method, [Map<String, dynamic> params = const {}]) async {
    if (method == 'sessions.patch') {
      patches.add(params);
      if (rejectModel) throw StateError('not applied');
      if (params.containsKey('thinkingLevel')) {
        if (!ignore) effort = params['thinkingLevel'] as String?;
        return {};
      }
      patched = params['model'] as String;
      current = patched!;
      return {};
    }
    if (method == 'sessions.list') {
      reads++;
      return {
        'sessions': [row],
      };
    }
    return super.request(method, params);
  }
}

void main() {
  test('model check uses provider, qualified ids and only unique legacy ids', () {
    final c = UiController(ModelGateway())..sessionKey = 'a';
    addTearDown(c.dispose);
    c.models = [
      {'id': 'shared', 'provider': 'one'},
      {'id': 'shared', 'provider': 'two'},
      {'id': 'org/model', 'provider': 'three'},
    ];
    c.sessions = [
      {'key': 'a', 'model': 'shared', 'modelProvider': 'two'},
    ];
    expect(gatewayModelSelected(c, c.models[0]), false);
    expect(gatewayModelSelected(c, c.models[1]), true);
    c.sessions = [
      {'key': 'a', 'model': 'one/shared'},
    ];
    expect(gatewayModelSelected(c, c.models[0]), true);
    c.sessions = [
      {'key': 'a', 'model': 'shared'},
    ];
    expect(c.models.any((m) => gatewayModelSelected(c, m)), false);
    c.sessions = [
      {'key': 'a', 'model': 'org/model', 'modelProvider': 'three'},
    ];
    expect(gatewayModelSelected(c, c.models[2]), true);
    expect(gatewayModelId({'id': 'three/org/model', 'provider': 'three'}), 'three/org/model');
    c.sessions = [
      {'key': 'other', 'model': 'one/shared'},
    ];
    expect(c.models.any((m) => gatewayModelSelected(c, m)), false);
  });

  test('only an unambiguous catalog entry can supply missing levels', () {
    final c = UiController(ModelGateway())..sessionKey = 'a';
    addTearDown(c.dispose);
    c.models = [
      {
        'id': 'shared',
        'provider': 'one',
        'thinkingOptions': ['high', 'ultra'],
      },
      {
        'id': 'shared',
        'provider': 'two',
        'thinkingOptions': ['max'],
      },
    ];
    c.sessions = [
      {'key': 'a', 'model': 'shared'},
    ];
    expect(ThinkingProfile.read(c).levels, isEmpty);
    c.sessions.single['modelProvider'] = 'one';
    expect(ThinkingProfile.read(c).levels.keys, ['high', 'ultra']);
    c.sessions.single['thinkingOptions'] = ['off', 'off', 'adaptive'];
    expect(ThinkingProfile.read(c).levels.keys, ['off', 'adaptive']);
    c.sessions.single['thinkingLevels'] = [
      {'id': 'max'},
    ];
    expect(ThinkingProfile.read(c).levels.keys, ['max']);
  });

  Finder level(String? id) => find.byKey(ValueKey(('effort', id)));
  testWidgets('effort stores the id not label; off, reset and dismissal differ', (tester) async {
    final g = ModelGateway();
    final c = UiController(g)
      ..sessionKey = 'a'
      ..sessions = [g.row];
    await tester.pumpWidget(home(c, buildLightTheme()));
    await tester.pumpAndSettle();
    final choosing = tester.state<ClawHomeState>(find.byType(ClawHome)).chooseModel();
    await tester.pumpAndSettle();
    ChoiceChip chip(String? id) => tester.widget<ChoiceChip>(level(id));
    expect(chip(null).selected, isTrue);
    expect((chip('low').label as Text).data, anyOf('开启', 'On'));
    expect(level('high'), findsNothing);
    for (final id in ['low', 'off', null]) {
      await tester.tap(level(id));
      await tester.pumpAndSettle();
      expect(g.patches.last, {'key': 'a', 'thinkingLevel': id});
      expect(chip(id).selected, isTrue);
      expect(find.byKey(const ValueKey('effort-error')), findsNothing);
    }
    expect(g.reads, 3);
    Navigator.of(tester.element(level(null))).pop();
    await tester.pumpAndSettle();
    await choosing;
    expect(g.patches, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('refused and unconfirmed efforts never become selected; retired sheets cannot write', (tester) async {
    final g = ModelGateway()..rejectModel = true;
    final c = UiController(g)
      ..sessionKey = 'a'
      ..sessions = [g.row];
    await tester.pumpWidget(home(c, buildLightTheme()));
    await tester.pumpAndSettle();
    final choosing = tester.state<ClawHomeState>(find.byType(ClawHome)).chooseModel();
    await tester.pumpAndSettle();
    for (final reject in [true, false]) {
      g.rejectModel = reject;
      g.ignore = !reject;
      await tester.tap(level('low'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('effort-error')), findsOneWidget);
      expect(tester.widget<ChoiceChip>(level(null)).selected, isTrue);
    }
    final stale = tester.widget<ChoiceChip>(level('low')).onSelected!;
    g.online = false;
    stale(true);
    g.online = true;
    c.sessions.single['model'] = 'another';
    stale(true);
    await c.select('b');
    stale(true);
    await tester.pumpAndSettle();
    expect(level('low'), findsNothing);
    expect(g.patches, hasLength(2));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await choosing;
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final reject in [false, true]) {
    testWidgets('model picker marks server current model and updates after patch ($reject)', (tester) async {
      final gateway = ModelGateway()..rejectModel = reject;
      final c = UiController(gateway)..sessionKey = 'a';
      c.sessions = [
        {'key': 'a', 'model': 'one/shared'},
      ];
      c.models = [
        {'id': 'shared', 'name': 'First', 'provider': 'one'},
        {'id': 'shared', 'name': 'Second', 'provider': 'two'},
      ];
      await tester.pumpWidget(home(c, buildLightTheme()));
      await tester.pumpAndSettle();
      final state = tester.state<ClawHomeState>(find.byType(ClawHome));
      var choosing = state.chooseModel();
      await tester.pumpAndSettle();
      ListTile row(String id) => tester.widget<ListTile>(find.byKey(ValueKey('gateway-model-$id')));
      expect(row('one/shared').trailing, isA<Icon>());
      expect(row('one/shared').selected, true);
      expect(find.byKey(const ValueKey('gateway-model-two/shared')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('gateway-provider-two')));
      await tester.pumpAndSettle();
      expect(row('two/shared').trailing, isNull);
      await tester.tap(find.byKey(const ValueKey('gateway-model-two/shared')));
      await tester.pumpAndSettle();
      await choosing;
      expect(gateway.patched, reject ? isNull : 'two/shared');
      choosing = state.chooseModel();
      await tester.pumpAndSettle();
      expect(row(reject ? 'one/shared' : 'two/shared').selected, true);
      await tester.tap(find.byKey(ValueKey('gateway-provider-${reject ? 'two' : 'one'}')));
      await tester.pumpAndSettle();
      expect(row(reject ? 'two/shared' : 'one/shared').selected, false);
      // Model changes received while the list is open are reflected live.
      c.error = '';
      c.sessions = [
        {'key': 'a', 'model': 'shared', 'modelProvider': 'two'},
      ];
      c.changed();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gateway-provider-two')));
      await tester.pumpAndSettle();
      expect(row('two/shared').selected, true);
      expect(find.byKey(const ValueKey('gateway-model-one/shared')), findsNothing);
      Navigator.of(tester.element(find.byKey(const ValueKey('gateway-model-two/shared')))).pop();
      await tester.pumpAndSettle();
      await choosing;
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
