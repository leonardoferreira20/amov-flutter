import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/screens/home_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

import 'f9_helpers.dart';

Future<void> _pull(WidgetTester t) async {
  await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
  await t.pumpAndSettle();
}

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  testWidgets('F9b-T1 Home vazia: puxar volta a pedir e mostra as notícias',
      (t) async {
    final news = FakeNews((c) async => c == 1 ? [] : [art(7)]);
    await t.pumpWidget(app(HomeScreen(news: news)));
    await t.pumpAndSettle();
    expect(find.text('Titulo 7'), findsNothing);
    await _pull(t);
    expect(news.calls, 2);
    expect(find.text('Titulo 7'), findsOneWidget);
  });

  testWidgets('F9b-T2 Home com erro: puxar recupera', (t) async {
    final news = FakeNews((c) async {
      if (c == 1) throw const NewsException('Sem ligação');
      return [art(3)];
    });
    await t.pumpWidget(app(HomeScreen(news: news)));
    await t.pumpAndSettle();
    expect(find.text('Sem ligação'), findsOneWidget);
    await _pull(t);
    expect(find.text('Titulo 3'), findsOneWidget);
    expect(find.text('Sem ligação'), findsNothing);
  });

  testWidgets('F9b-T3 Pesquisa sem resultados: puxar repete a pesquisa',
      (t) async {
    final news = FakeNews((c) async => c == 1 ? [] : [art(5)]);
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: news)));
    await submit(t, 'sol');
    await t.pumpAndSettle();
    expect(find.text('Sem resultados.'), findsOneWidget);
    await _pull(t);
    expect(news.calls, 2);
    expect(find.text('Titulo 5'), findsOneWidget);
  });

  testWidgets('F9b-T4 Pesquisa com erro (EN): puxar recupera', (t) async {
    appLanguage = AppLanguage.en;
    final news = FakeNews((c) async {
      if (c == 1) throw StateError('x');
      return [art(4)];
    });
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: news)));
    await submit(t, 'sun');
    await t.pumpAndSettle();
    expect(find.text('An unexpected error occurred.'), findsOneWidget);
    await _pull(t);
    expect(find.text('Titulo 4'), findsOneWidget);
  });

  testWidgets('F9b-T5 Pesquisa: rodar mantém texto, resultados e 1 só pedido',
      (t) async {
    final news = fixed([art(1), art(2)]);
    setView(t, 400, 800);
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: news)));
    await submit(t, 'sol');
    await t.pumpAndSettle();
    t.view.physicalSize = const Size(800, 400);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(news.calls, 1);
    expect(find.text('sol'), findsOneWidget);
    expect(find.text('Titulo 1'), findsOneWidget);
  });

  testWidgets('F9b-T6 Pesquisa landscape pequeno com letra 2.0x: sem overflow',
      (t) async {
    setView(t, 640, 360, scale: 2.0);
    await t.pumpWidget(
        MaterialApp(home: SearchScreen(news: fixed([art(1), art(2)]))));
    expect(t.takeException(), isNull);
    await submit(t, 'sol');
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets('F9b-T7 tablet portrait: Categoria em lista de 1 coluna',
      (t) async {
    setView(t, 800, 1280);
    await t.pumpWidget(app(CategoryNewsScreen(
        news: fixed([art(1), art(2)]), category: newsCategories.first)));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final a = t.getRect(find.text('Titulo 1'));
    final b = t.getRect(find.text('Titulo 2'));
    expect(b.top, greaterThan(a.top));
    expect(b.left, a.left);
  });

  testWidgets('F9b-T8 tablet landscape: Categoria em grelha (cartões lado a lado)',
      (t) async {
    setView(t, 1280, 800);
    await t.pumpWidget(app(CategoryNewsScreen(
        news: fixed([art(1), art(2)]), category: newsCategories.first)));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final a = t.getRect(find.text('Titulo 1'));
    final b = t.getRect(find.text('Titulo 2'));
    expect(b.top, a.top);
    expect(b.left, greaterThan(a.left));
  });

  testWidgets('F9b-T9 Detalhe landscape 640x360 letra 2.0x com texto longo: sem overflow',
      (t) async {
    setView(t, 640, 360, scale: 2.0);
    await t.pumpWidget(MaterialApp(
        home: DetailScreen(
      article: art(1, content: 'Texto muito longo. ' * 80),
      favorites: FavoritesController(),
      launcher: (_) async => true,
    )));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(Scrollable), findsWidgets);
    expect(find.text('Titulo 1'), findsWidgets);
  });

  testWidgets('F9b-T10 Home landscape sem notícias: scroll com puxar para atualizar e sem erro',
      (t) async {
    setView(t, 800, 400);
    await t.pumpWidget(app(HomeScreen(news: fixed([]))));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}
