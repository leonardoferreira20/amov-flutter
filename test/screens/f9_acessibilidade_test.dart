import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/widgets/article_card.dart';

import 'f9_helpers.dart';

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  testWidgets('cartão é um só nó de botão com título, fonte e data', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ArticleCard(article: art(1), onTap: () => taps++))));
    final node = t.getSemantics(find.byType(ArticleCard));
    expect(node.label, contains('Titulo 1'));
    expect(node.label, contains('Fonte 1'));
    expect(node.label, contains('01/12/2026'));
    expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(find.bySemanticsLabel(RegExp('Titulo 1')), findsOneWidget);
    await t.tap(find.byType(ArticleCard));
    expect(taps, 1);
    h.dispose();
  });

  testWidgets('imagens têm o título como semanticLabel (cartão e detalhe)',
      (t) async {
    final a = art(1, image: 'https://x.pt/a.png');
    await t.pumpWidget(MaterialApp(
        home: Scaffold(body: ArticleCard(article: a, onTap: () {}))));
    expect(t.widget<Image>(find.byType(Image)).semanticLabel, 'Titulo 1');
    await t.pumpWidget(MaterialApp(
        home: DetailScreen(article: a, favorites: FavoritesController())));
    expect(t.widget<Image>(find.byType(Image)).semanticLabel, 'Titulo 1');
  });

  testWidgets('carregamento tem rótulo "A carregar" / "Loading"', (t) async {
    final h = t.ensureSemantics();
    final never = FakeNews((_) => Completer<List<Article>>().future);
    await t.pumpWidget(MaterialApp(
        home: CategoryNewsScreen(
            news: never, category: newsCategories.first)));
    await t.pump();
    expect(find.bySemanticsLabel('A carregar'), findsOneWidget);
    appLanguage = AppLanguage.en;
    await t.pumpWidget(MaterialApp(
        home: CategoryNewsScreen(
            key: const ValueKey('en'),
            news: never,
            category: newsCategories.first)));
    await t.pump();
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    h.dispose();
  });

  testWidgets('erro e vazio são regiões vivas com o texto', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(MaterialApp(
        home: SearchScreen(news: FakeNews((_) async => []))));
    await submit(t, 'a');
    await t.pumpAndSettle();
    final empty = t.getSemantics(find.text('Sem resultados.'));
    expect(empty.label, 'Sem resultados.');
    expect(empty.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    h.dispose();
  });

  testWidgets('botões de ícone têm tooltip', (t) async {
    await t.pumpWidget(MaterialApp(
        home: CategoryNewsScreen(
            news: fixed([art(1)]), category: newsCategories.first)));
    await t.pumpAndSettle();
    expect(find.byTooltip('Atualizar'), findsOneWidget);
    await t.pumpWidget(MaterialApp(home: SearchScreen(news: fixed([]))));
    expect(find.byTooltip('Pesquisar'), findsOneWidget);
    await t.pumpWidget(MaterialApp(
        home: DetailScreen(
            article: art(1), favorites: FavoritesController())));
    expect(find.byTooltip('Adicionar aos favoritos'), findsOneWidget);
  });

  testWidgets('rótulos em inglês quando o idioma é EN', (t) async {
    appLanguage = AppLanguage.en;
    await t.pumpWidget(MaterialApp(
        home: DetailScreen(
            article: art(1), favorites: FavoritesController())));
    expect(find.byTooltip('Add to favorites'), findsOneWidget);
    expect(find.text('Open original article'), findsOneWidget);
    expect(find.text('Source: Fonte 1'), findsOneWidget);
  });
}
