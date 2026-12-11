import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/utils/i18n.dart';

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  NewsCategory byId(String id) => newsCategories.firstWhere((c) => c.id == id);

  test('11 categorias com ids únicos', () {
    expect(newsCategories.length, 11);
    expect(newsCategories.map((c) => c.id).toSet().length, 11);
  });

  test('gnewsCategory presentes são as 9 da GNews', () {
    final values = newsCategories
        .map((c) => c.gnewsCategory)
        .whereType<String>()
        .toSet();
    expect(values, {
      'general',
      'world',
      'nation',
      'business',
      'technology',
      'entertainment',
      'sports',
      'science',
      'health',
    });
  });

  test('cada categoria tem exatamente um destino', () {
    for (final c in newsCategories) {
      final gnews = c.gnewsCategory != null;
      final search = (c.searchPt?.isNotEmpty ?? false) &&
          (c.searchEn?.isNotEmpty ?? false);
      expect(gnews != search, isTrue, reason: c.id);
      expect(c.usesSearch, !gnews, reason: c.id);
    }
  });

  test('politics e culture usam pesquisa com termos certos', () {
    final politics = byId('politics');
    final culture = byId('culture');
    expect(politics.usesSearch, isTrue);
    expect(culture.usesSearch, isTrue);
    expect(politics.searchTerm(AppLanguage.pt), 'política');
    expect(politics.searchTerm(AppLanguage.en), 'politics');
    expect(culture.searchTerm(AppLanguage.pt), 'cultura');
    expect(culture.searchTerm(AppLanguage.en), 'culture');
  });

  test('name segue o idioma atual', () {
    final c = byId('sports');
    expect(c.name, 'Desporto');
    appLanguage = AppLanguage.en;
    expect(c.name, 'Sports');
  });
}
