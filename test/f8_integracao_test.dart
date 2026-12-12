import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/utils/routes.dart';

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
  FakeNews() : super(apiKey: 'k');

  final articles = [art(1), art(2)];
  int topCalls = 0;
  int categoryCalls = 0;
  int searchCalls = 0;
  AppLanguage? lastTopLang;
  String? lastQuery;

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) async {
    topCalls++;
    lastTopLang = lang;
    return articles;
  }

  @override
  Future<List<Article>> forCategory(NewsCategory category,
      {required AppLanguage lang, int max = 10}) async {
    categoryCalls++;
    return articles;
  }

  @override
  Future<List<Article>> search(String query,
      {required AppLanguage lang, int max = 10}) async {
    searchCalls++;
    lastQuery = query;
    return articles;
  }
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  late FakeNews news;
  late FavoritesController favorites;
  late SettingsController settings;

  Future<void> start(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 3000);
    addTearDown(t.view.reset);
    news = FakeNews();
    favorites = FavoritesController();
    settings = SettingsController();
    await t.pumpWidget(
      UFetchApp(news: news, favorites: favorites, settings: settings),
    );
    await t.pumpAndSettle();
  }

  testWidgets('arranque: Home com um só pedido, mantido ao trocar separadores',
      (t) async {
    await start(t);
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(news.topCalls, 1);
    await t.tap(find.byIcon(Icons.category));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.settings));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.home));
    await t.pumpAndSettle();
    expect(news.topCalls, 1);
  });

  testWidgets('mudar o idioma refaz o pedido da Home em inglês', (t) async {
    await start(t);
    expect(news.lastTopLang, AppLanguage.pt);
    await settings.setLanguage(AppLanguage.en);
    await t.pumpAndSettle();
    expect(news.topCalls, 2);
    expect(news.lastTopLang, AppLanguage.en);
  });

  testWidgets('a lupa só existe no Início e abre a Pesquisa', (t) async {
    await start(t);
    final bar = find.byType(AppBar);
    final lupa = find.descendant(of: bar, matching: find.byIcon(Icons.search));
    expect(lupa, findsOneWidget);
    await t.tap(find.byIcon(Icons.category));
    await t.pumpAndSettle();
    expect(lupa, findsNothing);
    await t.tap(find.byIcon(Icons.home));
    await t.pumpAndSettle();
    await t.tap(lupa);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'chuva');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(news.searchCalls, 1);
    expect(news.lastQuery, 'chuva');
    expect(find.text('Titulo 2'), findsOneWidget);
  });

  testWidgets('categoria abre a lista e voltar regressa às Categorias',
      (t) async {
    await start(t);
    await t.tap(find.byIcon(Icons.category));
    await t.pumpAndSettle();
    await t.tap(find.text('Desporto'));
    await t.pumpAndSettle();
    expect(find.byType(CategoryNewsScreen), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Desporto')),
      findsOneWidget,
    );
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(news.categoryCalls, 1);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.byType(CategoryNewsScreen), findsNothing);
    expect(find.text('Mostrar/ocultar'), findsOneWidget);
  });

  testWidgets('detalhe: o coração guarda no FavoritesController da app',
      (t) async {
    await start(t);
    await t.tap(find.text('Titulo 1'));
    await t.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);
    await t.tap(find.byIcon(Icons.favorite_border));
    await t.pumpAndSettle();
    expect(favorites.isFavorite('1'), isTrue);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.favorite));
    await t.pumpAndSettle();
    expect(find.text('Titulo 1'), findsOneWidget);
  });

  testWidgets('argumento errado ou em falta: mensagem sem exceção', (t) async {
    await start(t);
    final ctx = t.element(find.byType(BottomNavigationBar));
    Navigator.pushNamed(ctx, Routes.detail, arguments: 42);
    await t.pumpAndSettle();
    expect(find.text('Conteúdo indisponível.'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    Navigator.pushNamed(ctx, Routes.categoryNews);
    await t.pumpAndSettle();
    expect(find.text('Conteúdo indisponível.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('sem banner de debug', (t) async {
    await start(t);
    final app = t.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, isFalse);
  });

  testWidgets('trocar o NewsService injetado faz a Home pedir ao novo',
      (t) async {
    await start(t);
    final b = FakeNews();
    await t.pumpWidget(
      UFetchApp(news: b, favorites: favorites, settings: settings),
    );
    await t.pumpAndSettle();
    expect(b.topCalls, 1);
    expect(news.topCalls, 1);
  });
}
