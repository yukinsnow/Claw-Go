import 'package:claw_go/openclaw/remote_theme.dart';
import 'package:claw_go/ui/common/select_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget field(String value, ValueChanged<String>? onChanged) => SelectField<String>(
    label: 'Agent',
    value: value,
    options: const [('a', 'Lobster'), ('b', 'A name long enough that it has to be cut off somewhere')],
    onChanged: onChanged,
  );

  // The menu has no side padding: its rows are as wide as the menu itself.
  Rect menu(WidgetTester tester) => tester.getRect(find.byType(MenuItemButton).first);

  testWidgets('the menu lines up with its field and reports the choice', (tester) async {
    var value = 'a';
    await tester.pumpWidget(
      MaterialApp(
        theme: buildRemoteDarkTheme(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: 260,
                child: StatefulBuilder(builder: (_, set) => field(value, (v) => set(() => value = v))),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SelectField<String>));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(SelectField<String>));
    expect(menu(tester).left, moreOrLessEquals(box.left, epsilon: 0.5));
    expect(menu(tester).right, moreOrLessEquals(box.right, epsilon: 0.5));
    expect(menu(tester).top, greaterThanOrEqualTo(box.bottom));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(MenuItemButton).last);
    await tester.pumpAndSettle();
    expect(value, 'b');
    expect(find.byType(MenuItemButton), findsNothing);
  });

  testWidgets('works inside a dialog and stays shut when disabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildRemoteDarkTheme(),
        home: Scaffold(
          body: AlertDialog(
            content: SingleChildScrollView(child: Column(children: [field('a', null)])),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SelectField<String>));
    await tester.pumpAndSettle();
    expect(find.byType(MenuItemButton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
