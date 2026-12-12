import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/widgets/article_card.dart';

Future<int> pullWith(WidgetTester t, {String? error}) async {
  var calls = 0;
  await t.pumpWidget(MaterialApp(
    home: Scaffold(
      body: ArticleFeed(
        loading: false,
        error: error,
        articles: const [],
        emptyMessage: 'Vazio',
        onRetry: () async => calls++,
        onTap: (_) {},
      ),
    ),
  ));
  await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
  await t.pumpAndSettle();
  return calls;
}

void main() {
  testWidgets('puxar para atualizar sem notícias (vazio) volta a pedir',
      (t) async {
    expect(await pullWith(t), 1);
    expect(find.text('Vazio'), findsOneWidget);
  });

  testWidgets('puxar para atualizar com erro volta a pedir', (t) async {
    expect(await pullWith(t, error: 'Falhou'), 1);
    expect(find.text('Falhou'), findsOneWidget);
  });
}
