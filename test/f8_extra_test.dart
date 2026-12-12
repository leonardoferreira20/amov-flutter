import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

Article art(int i) => Article(
      id: '$i',
      title: 'Titulo $i',
      description: 'Descricao $i',
      content: 'Conteudo $i',
      url: 'https://x.pt/$i',
      publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: 'Fonte $i',
    );

class FakeNews extends NewsService {
  FakeNews({this.failTop = false}) : super(apiKey: 'k');

  final bool failTop;
  final articles = [art(1), art(2)];
  int topCalls = 0;
  AppLanguage? lastTopLang;

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) async {
    topCalls++;
    lastTopLang = lang;
    if (failTop) throw const NewsException('Falha da API de teste', statusCode: 500);
    return articles;
  }

  @override
  Future<List<Article>> forCategory(NewsCategory category,
          {required AppLanguage lang, int max = 10}) async =>
      articles;

  @override
  Future<List<Article>> search(String query,
          {required AppLanguage lang, int max = 10}) async =>
      articles;
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  late FakeNews news;
  late FavoritesController favorites;
  late SettingsController settings;

  Future<void> start(WidgetTester t,
      {Size size = const Size(400, 800), bool fail = false}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    news = FakeNews(failTop: fail);
    favorites = FavoritesController();
    settings = SettingsController();
    await t.pumpWidget(
      UFetchApp(news: news, favorites: favorites, settings: settings),
    );
    await t.pumpAndSettle();
  }

  int navIndex(WidgetTester t) =>
      t.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).currentIndex;

  Future<void> openSearch(WidgetTester t) async {
    await t.tap(find.descendant(
        of: find.byType(AppBar), matching: find.byIcon(Icons.search)));
    await t.pumpAndSettle();
  }

  testWidgets('Favoritos -> detalhe -> tirar o coração -> voltar: desaparece',
      (t) async {
    await start(t);
    await favorites.toggle(art(1));
    await t.tap(find.byIcon(Icons.favorite));
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 1'));
    await t.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);
    await t.tap(find.byTooltip('Remover dos favoritos'));
    await t.pumpAndSettle();
    expect(favorites.isFavorite('1'), isFalse);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Titulo 1'), findsNothing);
    expect(find.textContaining('Ainda não tens favoritos'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('detalhe a partir da Pesquisa usa o mesmo FavoritesController',
      (t) async {
    await start(t);
    await favorites.toggle(art(2));
    await openSearch(t);
    await t.enterText(find.byType(TextField), 'chuva');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 2'));
    await t.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);
    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 1'));
    await t.pumpAndSettle();
    expect(find.byTooltip('Adicionar aos favoritos'), findsOneWidget);
  });

  testWidgets('detalhe a partir da categoria usa o mesmo FavoritesController',
      (t) async {
    await start(t);
    await favorites.toggle(art(1));
    await t.tap(find.byIcon(Icons.category));
    await t.pumpAndSettle();
    await t.tap(find.text('Desporto'));
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 1'));
    await t.pumpAndSettle();
    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);
    await t.tap(find.byTooltip('Remover dos favoritos'));
    await t.pumpAndSettle();
    expect(favorites.isFavorite('1'), isFalse);
  });

  testWidgets('idioma EN: lupa, Pesquisa, categoria e argumento em falta',
      (t) async {
    await start(t);
    await settings.setLanguage(AppLanguage.en);
    await t.pumpAndSettle();
    expect(find.byTooltip('Search'), findsOneWidget);
    await openSearch(t);
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('Search word'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.category));
    await t.pumpAndSettle();
    await t.tap(find.text('Sports'));
    await t.pumpAndSettle();
    expect(find.byType(CategoryNewsScreen), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Sports')),
      findsOneWidget,
    );
    await t.pageBack();
    await t.pumpAndSettle();
    final ctx = t.element(find.byType(BottomNavigationBar));
    Navigator.pushNamed(ctx, '/detail');
    await t.pumpAndSettle();
    expect(find.text('Content unavailable.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('erro da API na Home: mensagem, retry, sem novo pedido ao trocar',
      (t) async {
    await start(t, fail: true);
    expect(find.text('Falha da API de teste'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(news.topCalls, 1);
    await t.tap(find.byIcon(Icons.settings));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.home));
    await t.pumpAndSettle();
    expect(news.topCalls, 1);
    await t.tap(find.text('Tentar de novo'));
    await t.pumpAndSettle();
    expect(news.topCalls, 2);
  });

  testWidgets('idioma mudado em Configurações: Home pede 1 vez em EN',
      (t) async {
    await start(t);
    await t.tap(find.byIcon(Icons.settings));
    await t.pumpAndSettle();
    await t.tap(find.text('English'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.home));
    await t.pumpAndSettle();
    expect(news.topCalls, 2);
    expect(news.lastTopLang, AppLanguage.en);
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(find.text('Top stories'), findsOneWidget);
  });

  Future<void> percurso(WidgetTester t, Size size) async {
    // Desmonta a app anterior (senão o estado da navegação é reaproveitado).
    await t.pumpWidget(const SizedBox());
    await start(t, size: size);
    await openSearch(t);
    expect(find.byType(SearchScreen), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Titulo 1'));
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 1'));
    await t.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.category));
    await t.pumpAndSettle();
    await t.tap(find.text('Desporto'));
    await t.pumpAndSettle();
    expect(find.byType(CategoryNewsScreen), findsOneWidget);
    await t.ensureVisible(find.text('Titulo 2'));
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 2'));
    await t.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  }

  testWidgets('telemóvel portrait e landscape: percurso sem exceções',
      (t) async {
    await percurso(t, const Size(400, 800));
    await percurso(t, const Size(800, 400));
  });

  testWidgets('tablet portrait e landscape: percurso sem exceções', (t) async {
    await percurso(t, const Size(800, 1280));
    await percurso(t, const Size(1280, 800));
  });

  testWidgets('voltar mantém o separador de onde se saiu', (t) async {
    await start(t);
    await favorites.toggle(art(1));
    await t.tap(find.byIcon(Icons.favorite));
    await t.pumpAndSettle();
    await t.tap(find.text('Titulo 1'));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(navIndex(t), 2);
    await t.tap(find.byIcon(Icons.home));
    await t.pumpAndSettle();
    await openSearch(t);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(navIndex(t), 0);
    expect(news.topCalls, 1);
  });
}
