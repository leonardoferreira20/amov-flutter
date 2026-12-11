import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/home_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/utils/routes.dart';

Article art(int i) => Article(
      id: '$i',
      title: 'Titulo $i',
      description: '',
      content: '',
      url: 'https://x.pt/$i',
      publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: 'Fonte $i',
    );

class FakeNews extends NewsService {
  FakeNews({this.articles = const [], this.error}) : super(apiKey: 'k');

  final List<Article> articles;
  final NewsException? error;
  int calls = 0;
  String? lastQuery;
  AppLanguage? lastLang;

  Future<List<Article>> _answer() async {
    calls++;
    if (error != null) throw error!;
    return articles;
  }

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) =>
      _answer();

  @override
  Future<List<Article>> forCategory(NewsCategory category,
          {required AppLanguage lang, int max = 10}) =>
      _answer();

  @override
  Future<List<Article>> search(String query,
      {required AppLanguage lang, int max = 10}) {
    lastQuery = query;
    lastLang = lang;
    return _answer();
  }
}

Object? detailArgs;

Widget app(Widget home) => MaterialApp(
      home: home,
      routes: {
        Routes.detail: (ctx) {
          detailArgs = ModalRoute.of(ctx)!.settings.arguments;
          return const Scaffold(body: Text('DETALHE'));
        },
      },
    );

void main() {
  setUp(() {
    appLanguage = AppLanguage.pt;
    detailArgs = null;
  });

  group('Home', () {
    testWidgets('com dados: destaques e recentes, um só pedido', (t) async {
      final news = FakeNews(articles: [for (var i = 1; i <= 5; i++) art(i)]);
      // Ecrã alto: a lista é lazy e "Recentes" ficaria fora da área visível.
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(400, 3000);
      addTearDown(t.view.reset);
      await t.pumpWidget(app(HomeScreen(news: news)));
      await t.pumpAndSettle();
      expect(find.text('U-Fetch'), findsOneWidget);
      expect(find.text('Destaques'), findsOneWidget);
      expect(find.text('Recentes'), findsOneWidget);
      expect(find.text('Titulo 1'), findsOneWidget);
      expect(news.calls, 1);
    });

    testWidgets('vazio', (t) async {
      await t.pumpWidget(app(HomeScreen(news: FakeNews())));
      await t.pumpAndSettle();
      expect(find.text('Sem notícias de momento.'), findsOneWidget);
    });

    testWidgets('erro com tentar de novo', (t) async {
      final news = FakeNews(error: const NewsException('Falhou'));
      await t.pumpWidget(app(HomeScreen(news: news)));
      await t.pumpAndSettle();
      expect(find.text('Falhou'), findsOneWidget);
      await t.tap(find.text('Tentar de novo'));
      await t.pumpAndSettle();
      expect(news.calls, 2);
    });

    testWidgets('toque na notícia abre o detalhe com o artigo', (t) async {
      await t.pumpWidget(app(HomeScreen(news: FakeNews(articles: [art(1)]))));
      await t.pumpAndSettle();
      await t.tap(find.text('Titulo 1'));
      await t.pumpAndSettle();
      expect(find.text('DETALHE'), findsOneWidget);
      expect((detailArgs as Article).id, '1');
    });

    testWidgets('largura larga usa grelha, estreita usa lista', (t) async {
      final news = FakeNews(articles: [for (var i = 1; i <= 4; i++) art(i)]);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1200, 800);
      addTearDown(t.view.reset);
      await t.pumpWidget(app(HomeScreen(news: news)));
      await t.pumpAndSettle();
      expect(find.byType(SliverGrid), findsWidgets);
      expect(find.byType(SliverList), findsNothing);

      t.view.physicalSize = const Size(400, 800);
      await t.pumpAndSettle();
      expect(find.byType(SliverGrid), findsNothing);
      expect(find.byType(SliverList), findsWidgets);
    });
  });

  group('Categoria', () {
    final cat = newsCategories.first;

    testWidgets('com dados', (t) async {
      await t.pumpWidget(app(CategoryNewsScreen(
          news: FakeNews(articles: [art(1), art(2)]), category: cat)));
      await t.pumpAndSettle();
      expect(find.text('Geral'), findsOneWidget);
      expect(find.text('Titulo 2'), findsOneWidget);
    });

    testWidgets('vazio', (t) async {
      await t.pumpWidget(
          app(CategoryNewsScreen(news: FakeNews(), category: cat)));
      await t.pumpAndSettle();
      expect(find.text('Sem notícias nesta categoria.'), findsOneWidget);
    });

    testWidgets('erro e botão atualizar', (t) async {
      final news = FakeNews(error: const NewsException('Sem rede'));
      await t.pumpWidget(app(CategoryNewsScreen(news: news, category: cat)));
      await t.pumpAndSettle();
      expect(find.text('Sem rede'), findsOneWidget);
      await t.tap(find.byIcon(Icons.refresh));
      await t.pumpAndSettle();
      expect(news.calls, 2);
    });

    testWidgets('toque na notícia', (t) async {
      await t.pumpWidget(app(CategoryNewsScreen(
          news: FakeNews(articles: [art(7)]), category: cat)));
      await t.pumpAndSettle();
      await t.tap(find.text('Titulo 7'));
      await t.pumpAndSettle();
      expect((detailArgs as Article).id, '7');
    });
  });

  group('Pesquisa', () {
    testWidgets('texto vazio não faz pedido', (t) async {
      final news = FakeNews(articles: [art(1)]);
      await t.pumpWidget(app(SearchScreen(news: news)));
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.tap(find.byIcon(Icons.search));
      await t.pumpAndSettle();
      expect(news.calls, 0);
    });

    testWidgets('só pesquisa ao submeter; mostra resultados', (t) async {
      final news = FakeNews(articles: [art(1)]);
      await t.pumpWidget(app(SearchScreen(news: news)));
      await t.enterText(find.byType(TextField), 'sol');
      await t.pump();
      expect(news.calls, 0);
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(news.calls, 1);
      expect(news.lastQuery, 'sol');
      expect(find.text('Titulo 1'), findsOneWidget);
    });

    testWidgets('sem resultados', (t) async {
      await t.pumpWidget(app(SearchScreen(news: FakeNews())));
      await t.enterText(find.byType(TextField), 'xyz');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(find.text('Sem resultados.'), findsOneWidget);
    });

    testWidgets('erro', (t) async {
      await t.pumpWidget(app(SearchScreen(
          news: FakeNews(error: const NewsException('Erro X')))));
      await t.enterText(find.byType(TextField), 'a');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(find.text('Erro X'), findsOneWidget);
    });

    testWidgets('filtro de idioma repete a pesquisa em EN', (t) async {
      final news = FakeNews(articles: [art(1)]);
      await t.pumpWidget(app(SearchScreen(news: news)));
      await t.enterText(find.byType(TextField), 'sun');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(news.lastLang, AppLanguage.pt);
      await t.tap(find.text('EN'));
      await t.pumpAndSettle();
      expect(news.lastLang, AppLanguage.en);
      expect(news.calls, 2);
    });

    testWidgets('toque na notícia', (t) async {
      await t.pumpWidget(
          app(SearchScreen(news: FakeNews(articles: [art(3)]))));
      await t.enterText(find.byType(TextField), 'a');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      await t.tap(find.text('Titulo 3'));
      await t.pumpAndSettle();
      expect((detailArgs as Article).id, '3');
    });
  });
}
