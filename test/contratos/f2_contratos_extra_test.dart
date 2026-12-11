import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

class _RecordingNews extends NewsService {
  final calls = <String>[];

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) async {
    calls.add('top:$category:${lang.code}');
    return [];
  }

  @override
  Future<List<Article>> search(
    String query, {
    required AppLanguage lang,
    int max = 10,
  }) async {
    calls.add('search:$query:${lang.code}');
    return [];
  }
}

Article _art(String id) => Article(
      id: id,
      title: 't$id',
      description: '',
      content: '',
      url: 'https://x/$id',
      publishedAt: DateTime.utc(2026, 1, 1),
      sourceName: 's',
    );

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  test('F2-T1 Article.fromGNews tolera campos opcionais em falta', () {
    final a = Article.fromGNews({
      'title': 'Olá',
      'url': 'https://a.pt/1',
      'publishedAt': '2026-12-01T10:00:00Z',
      'image': '',
      'source': 'não é mapa',
    });
    expect(a.id, Uri.encodeComponent('https://a.pt/1'));
    expect(a.id.contains('/'), isFalse);
    expect(a.image, isNull);
    expect(a.sourceName, '');
    expect(a.description, '');
  });

  test('F2-T2 Article.fromGNews rejeita título/url/data em falta ou inválida', () {
    final base = {
      'title': 'T',
      'url': 'https://a.pt',
      'publishedAt': '2026-12-01T10:00:00Z',
    };
    for (final k in ['title', 'url', 'publishedAt']) {
      final m = Map<String, dynamic>.of(base)..remove(k);
      expect(() => Article.fromGNews(m), throwsFormatException, reason: k);
    }
    expect(
      () => Article.fromGNews({...base, 'publishedAt': 'ontem'}),
      throwsFormatException,
    );
  });

  test('F2-T3 toMap/fromMap faz round trip e só usa String/null', () {
    final a = Article.fromGNews({
      'id': 'abc',
      'title': 'T',
      'url': 'https://a.pt',
      'publishedAt': '2026-12-01T10:00:00+01:00',
      'source': {'name': 'Fonte', 'url': 'https://f.pt'},
    });
    final m = a.toMap();
    expect(m.values.every((v) => v == null || v is String), isTrue);
    expect(m['publishedAt'], '2026-12-01T09:00:00.000Z');
    final b = Article.fromMap(m);
    expect(b.toMap(), m);
    expect(() => Article.fromMap({'title': 'x'}), throwsFormatException);
  });

  test('F2-T4 newsCategories: 11 ids únicos, pesquisa PT/EN coerente', () {
    expect(newsCategories.length, 11);
    expect(newsCategories.map((c) => c.id).toSet().length, 11);
    for (final c in newsCategories) {
      if (c.usesSearch) {
        expect(c.searchTerm(AppLanguage.pt), isNotEmpty, reason: c.id);
        expect(c.searchTerm(AppLanguage.en), isNotEmpty, reason: c.id);
      } else {
        expect(c.searchPt, isNull, reason: c.id);
      }
    }
    expect(newsCategories.where((c) => c.usesSearch).map((c) => c.id),
        containsAll(['politics', 'culture']));
  });

  test('F2-T5 forCategory encaminha para top-headlines ou pesquisa', () async {
    final svc = _RecordingNews();
    final tech = newsCategories.firstWhere((c) => c.id == 'technology');
    final pol = newsCategories.firstWhere((c) => c.id == 'politics');
    await svc.forCategory(tech, lang: AppLanguage.pt);
    await svc.forCategory(pol, lang: AppLanguage.en);
    await svc.forCategory(pol, lang: AppLanguage.pt);
    expect(svc.calls, ['top:technology:pt', 'search:politics:en', 'search:política:pt']);
  });

  test('F2-T6 SettingsController: idioma, notificações e categorias vazias', () async {
    final s = SettingsController();
    var n = 0;
    s.addListener(() => n++);
    expect(tr('a', 'b'), 'a');
    await s.setLanguage(AppLanguage.pt);
    expect(n, 0);
    await s.setLanguage(AppLanguage.en);
    expect(n, 1);
    expect(tr('a', 'b'), 'b');
    for (final c in newsCategories) {
      await s.setVisible(c, false);
    }
    expect(s.visibleCategories, isEmpty);
    await s.setVisible(newsCategories.first, false);
    expect(n, 12);
    await s.setVisible(newsCategories[3], true);
    expect(s.visibleCategories.single.id, newsCategories[3].id);
    expect(AppLanguage.fromCode('xx'), AppLanguage.pt);
    expect(AppLanguage.fromCode(null), AppLanguage.pt);
    expect(AppLanguage.fromCode('en'), AppLanguage.en);
  });

  test('F2-T7 FavoritesController: toggle, ids repetidos, remove inexistente', () async {
    final repo = MemoryFavoritesRepository([_art('1'), _art('1'), _art('2')]);
    final c = FavoritesController(repository: repo);
    var n = 0;
    c.addListener(() => n++);
    await c.load();
    expect(c.favorites.map((a) => a.id), ['1', '2']);
    expect(() => c.favorites.add(_art('9')), throwsUnsupportedError);
    await c.remove('zzz');
    expect(n, 1);
    await c.toggle(_art('1'));
    expect(c.isFavorite('1'), isFalse);
    await c.toggle(_art('3'));
    expect(c.favorites.map((a) => a.id), ['2', '3']);
    final c2 = FavoritesController(repository: repo);
    await c2.load();
    expect(c2.favorites.map((a) => a.id), ['2', '3']);
  });

  testWidgets('F2-T8 4 separadores navegam e mudar idioma traduz a barra', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = SettingsController();
    await tester.pumpWidget(UFetchApp(
      news: _RecordingNews(),
      favorites: FavoritesController(),
      settings: settings,
    ));
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    for (final l in ['Categorias', 'Favoritos', 'Configurações', 'Início']) {
      await tester.tap(find.descendant(
          of: find.byType(BottomNavigationBar), matching: find.text(l)));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await settings.setLanguage(AppLanguage.en);
    await tester.pump();
    expect(
      find.descendant(
          of: find.byType(BottomNavigationBar), matching: find.text('Favorites')),
      findsOneWidget,
    );
    expect(find.text('Favoritos'), findsNothing);
  });
}
