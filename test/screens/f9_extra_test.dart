import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/screens/home_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/widgets/article_card.dart';

import 'f9_helpers.dart';

class _FailingRepo implements FavoritesRepository {
  @override
  Future<List<Article>> load() async => [];
  @override
  Future<void> save(Article article) async => throw Exception('falhou');
  @override
  Future<void> delete(String id) async => throw Exception('falhou');
}

Future<void> _pumpDetail(WidgetTester t, Article a,
    {FavoritesController? fav, UrlLauncher? launcher}) =>
    t.pumpWidget(MaterialApp(
        home: DetailScreen(
      article: a,
      favorites: fav ?? FavoritesController(),
      launcher: launcher ?? (_) async => true,
    )));

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  testWidgets('X1 marcador: variantes removidas, só o do fim', (t) async {
    for (final (raw, shown) in [
      ('Texto [1 chars]', 'Texto'),
      ('Texto…[2563 chars]', 'Texto'),
      ('Texto … [7 chars]  \n', 'Texto'),
      ('A [3 chars] B [9 chars]', 'A [3 chars] B'),
      ('Texto [abc chars]', 'Texto [abc chars]'),
    ]) {
      await _pumpDetail(t, art(1, content: raw));
      await t.pump();
      expect(find.text(shown), findsOneWidget, reason: raw);
    }
    await _pumpDetail(t, art(1, content: '… [5 chars]'));
    expect(find.textContaining('chars'), findsNothing);
  });

  testWidgets('X2 Recentes: datas iguais e menos de 4 artigos', (t) async {
    setView(t, 400, 3000);
    final same = DateTime.utc(2026, 12, 2);
    await t.pumpWidget(app(HomeScreen(
        news: fixed([for (var i = 1; i <= 6; i++) art(i, at: same)]))));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    for (var i = 1; i <= 6; i++) {
      expect(find.text('Titulo $i'), findsOneWidget);
    }
    // 3 artigos: só Destaques, sem secção Recentes vazia.
    // Chave nova: senão o estado da Home anterior (6 artigos) é reaproveitado.
    await t.pumpWidget(app(HomeScreen(
        key: UniqueKey(), news: fixed([art(1), art(2), art(3)]))));
    await t.pumpAndSettle();
    expect(find.text('Destaques'), findsOneWidget);
    expect(find.text('Recentes'), findsNothing);
  });

  testWidgets('X3 Home: dois refrescos falhados seguidos e depois recupera',
      (t) async {
    final news = FakeNews((c) async {
      if (c == 1) return [art(1)];
      if (c == 4) return [art(9)];
      throw StateError('x');
    });
    await t.pumpWidget(app(HomeScreen(news: news)));
    await t.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
      await t.pumpAndSettle();
      expect(find.text('Titulo 1'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
    }
    await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(news.calls, 4);
    expect(find.text('Titulo 9'), findsOneWidget);
    expect(find.text('Titulo 1'), findsNothing);
  });

  testWidgets('X4 Pesquisa: troca de chip sem texto não faz pedido',
      (t) async {
    final news = fixed([art(1)]);
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: news)));
    await t.tap(find.text('EN'));
    await t.pumpAndSettle();
    expect(news.calls, 0);
    expect(find.text('Escreva uma palavra e pesquise.'), findsOneWidget);
  });

  testWidgets('X5 Pesquisa: resposta antiga ignorada; chip limpa a lista',
      (t) async {
    final first = Completer<List<Article>>();
    final news = FakeNews((c) => switch (c) {
          1 => first.future,
          2 => Future.value([art(2)]),
          _ => Completer<List<Article>>().future,
        });
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: news)));
    await submit(t, 'a');
    await t.pump();
    await submit(t, 'b'); // 2.ª pesquisa enquanto a 1.ª está em curso
    await t.pumpAndSettle();
    first.complete([art(1)]); // chega tarde
    await t.pumpAndSettle();
    expect(find.text('Titulo 2'), findsOneWidget);
    expect(find.text('Titulo 1'), findsNothing);
    // Trocar o chip: lista limpa e spinner de ecrã inteiro (3.º pedido pendente).
    await t.tap(find.text('EN'));
    await t.pump();
    expect(find.text('Titulo 2'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(news.calls, 3);
  });

  testWidgets('X6 Detalhe: favorito falha duas vezes; lançador que lança volta a abrir',
      (t) async {
    final fav = FavoritesController(repository: _FailingRepo());
    var n = 0;
    await _pumpDetail(t, art(1), fav: fav, launcher: (_) async {
      n++;
      throw StateError('x');
    });
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byTooltip('Adicionar aos favoritos'));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      ScaffoldMessenger.of(t.element(find.byType(Scaffold)))
          .removeCurrentSnackBar();
      await t.pump();
    }
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(n, 2); // a exceção não deixa o botão bloqueado
  });

  testWidgets('X7 Semantics do cartão com fonte vazia', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(app(ArticleCard(
        article: Article(
          id: '1',
          title: 'Titulo',
          description: '',
          content: '',
          url: 'https://x.pt/1',
          image: null,
          publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
          sourceName: '',
        ),
        onTap: () {})));
    final node = t.getSemantics(find.byType(ArticleCard));
    expect(node.label, contains('Titulo'));
    expect(t.takeException(), isNull);
    expect(find.bySemanticsLabel(RegExp('Titulo')), findsOneWidget);
    h.dispose();
  });

  testWidgets('X8 Home em 320x480 e 1920x1080 com letra 2.0x: sem overflow',
      (t) async {
    final list = [for (var i = 1; i <= 8; i++) art(i, title: 'Titulo longo ' * 8)];
    for (final (w, h) in [(320.0, 480.0), (1920.0, 1080.0)]) {
      setView(t, w, h, scale: 2.0);
      await t.pumpWidget(app(HomeScreen(news: fixed(list))));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: '${w}x$h');
      expect(find.text('U-Fetch'), findsOneWidget);
      expect(find.text('Destaques'), findsOneWidget);
    }
  });

  testWidgets('X9 rotação com a lista carregada mantém scroll e estado',
      (t) async {
    final news = fixed([for (var i = 1; i <= 10; i++) art(i)]);
    setView(t, 400, 800);
    await t.pumpWidget(app(HomeScreen(news: news)));
    await t.pumpAndSettle();
    await t.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await t.pumpAndSettle();
    final before = t.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
    expect(before, greaterThan(0));
    t.view.physicalSize = const Size(800, 400);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(news.calls, 1); // rodar não repete o pedido
    final after = t.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
    expect(after, greaterThan(0));
  });
}
