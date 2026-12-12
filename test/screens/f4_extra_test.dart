import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/home_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/widgets/article_card.dart';

Article art(int i, {String? title, String? source, String? image}) => Article(
      id: '$i',
      title: title ?? 'Titulo $i',
      description: '',
      content: '',
      url: 'https://x.pt/$i',
      image: image,
      publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: source ?? 'Fonte $i',
    );

/// Serviço falso: cada pedido é respondido pela função [handler] (pode usar Completers).
class FakeNews extends NewsService {
  FakeNews(this.handler) : super(apiKey: 'k');

  Future<List<Article>> Function(int call, String? query) handler;
  int calls = 0;

  Future<List<Article>> _go(String? q) => handler(++calls, q);

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) =>
      _go(null);

  @override
  Future<List<Article>> forCategory(NewsCategory category,
          {required AppLanguage lang, int max = 10}) =>
      _go(null);

  @override
  Future<List<Article>> search(String query,
          {required AppLanguage lang, int max = 10}) =>
      _go(query);
}

FakeNews fixed(List<Article> l) => FakeNews((_, _) async => l);

void size(WidgetTester t, double w, double h) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(w, h);
  addTearDown(t.view.reset);
}

Widget app(Widget home) => MaterialApp(home: home);

Future<void> submit(WidgetTester t, String q) async {
  await t.enterText(find.byType(TextField), q);
  await t.testTextInput.receiveAction(TextInputAction.search);
}

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  testWidgets('F4-T1 Home com exatamente 3 artigos: sem secção Recentes',
      (t) async {
    size(t, 400, 3000);
    await t.pumpWidget(
        app(HomeScreen(news: fixed([for (var i = 1; i <= 3; i++) art(i)]))));
    await t.pumpAndSettle();
    expect(find.text('Destaques'), findsOneWidget);
    expect(find.text('Recentes'), findsNothing);
    expect(find.byType(ArticleCard), findsNWidgets(3));
  });

  testWidgets('F4-T2 Home: erro e depois "Tentar de novo" mostra as notícias',
      (t) async {
    final news = FakeNews((call, _) async => call == 1
        ? throw const NewsException('Sem rede', statusCode: null)
        : [art(1)]);
    await t.pumpWidget(app(HomeScreen(news: news)));
    await t.pumpAndSettle();
    expect(find.text('Sem rede'), findsOneWidget);
    await t.tap(find.text('Tentar de novo'));
    await t.pumpAndSettle();
    expect(find.text('Sem rede'), findsNothing);
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(news.calls, 2);
  });

  testWidgets('F4-T3 Categoria: puxar para atualizar repete o pedido',
      (t) async {
    final news = fixed([art(1), art(2)]);
    await t.pumpWidget(app(
        CategoryNewsScreen(news: news, category: newsCategories.first)));
    await t.pumpAndSettle();
    await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(news.calls, 2);
    expect(find.text('Titulo 1'), findsOneWidget);
  });

  testWidgets('F4-T4 Categoria: cada NewsException mostra a sua mensagem',
      (t) async {
    for (final code in [401, 403, 429, 500, null]) {
      final msg = 'Erro $code';
      await t.pumpWidget(app(CategoryNewsScreen(
          key: ValueKey(code), // novo State em cada volta
          news: FakeNews(
              (_, _) async => throw NewsException(msg, statusCode: code)),
          category: newsCategories.first)));
      await t.pumpAndSettle();
      expect(find.text(msg), findsOneWidget, reason: 'código $code');
      expect(find.text('Tentar de novo'), findsOneWidget);
    }
  });

  testWidgets('F4-T5 Pesquisa só com espaços: sem pedido e mantém a dica',
      (t) async {
    final news = fixed([art(1)]);
    await t.pumpWidget(app(SearchScreen(news: news)));
    await submit(t, '   ');
    await t.pumpAndSettle();
    expect(news.calls, 0);
    expect(find.text('Escreva uma palavra e pesquise.'), findsOneWidget);
  });

  testWidgets('F4-T6 Pesquisa: resposta antiga chega depois e é ignorada',
      (t) async {
    final first = Completer<List<Article>>();
    final second = Completer<List<Article>>();
    final news = FakeNews((call, _) => call == 1 ? first.future : second.future);
    await t.pumpWidget(app(SearchScreen(news: news)));
    await submit(t, 'um');
    await t.pump();
    await submit(t, 'dois');
    await t.pump();
    second.complete([art(2, title: 'Segunda')]);
    await t.pumpAndSettle();
    first.complete([art(1, title: 'Primeira')]);
    await t.pumpAndSettle();
    expect(find.text('Segunda'), findsOneWidget);
    expect(find.text('Primeira'), findsNothing);
    expect(news.calls, 2);
  });

  testWidgets('F4-T7 Limite 599/600 px: portrait = lista, landscape = grelha',
      (t) async {
    final news = fixed([art(1), art(2)]);
    size(t, 599, 900);
    await t.pumpWidget(app(
        CategoryNewsScreen(news: news, category: newsCategories.first)));
    await t.pumpAndSettle();
    expect(find.byType(SliverList), findsWidgets);
    expect(find.byType(SliverGrid), findsNothing);
    t.view.physicalSize = const Size(600, 900); // ainda portrait
    await t.pumpAndSettle();
    expect(find.byType(SliverList), findsWidgets);
    expect(find.byType(SliverGrid), findsNothing);
    t.view.physicalSize = const Size(900, 599); // landscape
    await t.pumpAndSettle();
    expect(find.byType(SliverGrid), findsWidgets);
    expect(find.byType(SliverList), findsNothing);
  });

  testWidgets('F4-T8 Rotação portrait->landscape não repete o pedido',
      (t) async {
    final news = fixed([for (var i = 1; i <= 4; i++) art(i)]);
    size(t, 400, 800);
    await t.pumpWidget(app(HomeScreen(news: news)));
    await t.pumpAndSettle();
    t.view.physicalSize = const Size(800, 400);
    await t.pumpAndSettle();
    expect(news.calls, 1);
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('F4-T9 Título e fonte muito compridos em 320 px: sem overflow',
      (t) async {
    size(t, 320, 700);
    final long = 'Palavra ' * 80;
    await t.pumpWidget(app(Scaffold(
        body: SingleChildScrollView(
            child: ArticleCard(
                article: art(1, title: long, source: 'Fonte ' * 60),
                onTap: () {})))));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(ArticleCard), findsOneWidget);
  });

  testWidgets('F4-T10 Imagem que falha ou em falta: mostra placeholder',
      (t) async {
    await t.pumpWidget(app(Scaffold(
        body: SingleChildScrollView(
            child: Column(children: [
      ArticleCard(
          article: art(1, image: 'http://invalido.test/x.png'), onTap: () {}),
      ArticleCard(article: art(2), onTap: () {}),
    ])))));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNWidgets(2));
  });
}
