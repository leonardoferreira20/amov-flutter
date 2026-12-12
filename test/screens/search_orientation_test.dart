import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/utils/i18n.dart';

import 'f9_helpers.dart';

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  testWidgets('landscape: campo ao lado dos resultados', (t) async {
    setView(t, 800, 400);
    await t.pumpWidget(
        MaterialApp(home: SearchScreen(news: fixed([art(1), art(2)]))));
    await submit(t, 'sol');
    await t.pumpAndSettle();
    final field = t.getRect(find.byType(TextField));
    final res = t.getRect(find.text(art(1).title));
    expect(field.right, lessThanOrEqualTo(res.left));
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets('rodar mantém o foco do campo', (t) async {
    setView(t, 400, 800);
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: fixed([]))));
    await t.tap(find.byType(TextField));
    await t.pump();
    final before = t.state<EditableTextState>(find.byType(EditableText));
    expect(before.widget.focusNode.hasFocus, isTrue);
    setView(t, 800, 400);
    await t.pump();
    final after = t.state<EditableTextState>(find.byType(EditableText));
    expect(identical(after, before), isTrue);
    expect(after.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('portrait: campo por cima dos resultados', (t) async {
    setView(t, 400, 800);
    await t.pumpWidget(
        MaterialApp(home: SearchScreen(news: fixed([art(1), art(2)]))));
    await submit(t, 'sol');
    await t.pumpAndSettle();
    final field = t.getRect(find.byType(TextField));
    final res = t.getRect(find.text(art(1).title));
    expect(field.bottom, lessThanOrEqualTo(res.top));
  });
}
