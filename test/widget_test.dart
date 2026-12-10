import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:u_fetch/main.dart';

void main() {
  testWidgets('Smoke test: ecrã vazio U-Fetch', (WidgetTester tester) async {
    await tester.pumpWidget(const UFetchApp());

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('U-Fetch')),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
