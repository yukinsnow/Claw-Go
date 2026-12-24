import 'package:claw_go/main.dart';
import 'package:claw_go/openclaw/about_page.dart';
import 'package:claw_go/openclaw/home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> openSettings(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), child: const OpenClawApp()));
    await tester.pumpAndSettle();
    tester.state<ClawHomeState>(find.byType(ClawHome)).openSettings();
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 250, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('language follows the system, switches at once and survives a relaunch', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('zh', 'CN')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await openSettings(tester);
    expect(find.text('会话显示'), findsOneWidget);
    await show(tester, find.byKey(const ValueKey('app-language')));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await openSettings(tester);
    expect(find.text('会话显示'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('settings lead to the source, upstream and licences', (tester) async {
    await openSettings(tester);
    await show(tester, find.byKey(const ValueKey('about-claw-go')));
    await tester.tap(find.byKey(const ValueKey('about-claw-go')));
    await tester.pumpAndSettle();
    expect(find.byType(RemoteAboutPage), findsOneWidget);
    expect(find.byKey(const ValueKey('remote-about-homepage')), findsOneWidget);
    await show(tester, find.byKey(const ValueKey('remote-about-licenses')));
    expect(find.byKey(const ValueKey('remote-about-upstream')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
