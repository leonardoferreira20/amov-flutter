import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

/// Espião: grava as chamadas e devolve lista vazia.
class _Spy extends NewsService {
  final List<Map<String, Object?>> calls = [];

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) async {
    calls.add({'method': 'topHeadlines', 'arg': category, 'lang': lang, 'max': max});
    return [];
  }

  @override
  Future<List<Article>> search(
    String query, {
    required AppLanguage lang,
    int max = 10,
  }) async {
    calls.add({'method': 'search', 'arg': query, 'lang': lang, 'max': max});
    return [];
  }
}

/// Cliente que regista se foi fechado; send nunca é usado.
class _ClosingClient extends http.BaseClient {
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw StateError('sem rede');

  @override
  void close() => closed = true;
}

NewsCategory _cat(String id) => newsCategories.firstWhere((c) => c.id == id);

void main() {
  test('general chama topHeadlines(category: general)', () async {
    final spy = _Spy();
    await spy.forCategory(_cat('general'), lang: AppLanguage.pt);
    expect(spy.calls, [
      {'method': 'topHeadlines', 'arg': 'general', 'lang': AppLanguage.pt, 'max': 10},
    ]);
  });

  test('sports em EN chama topHeadlines(sports, en)', () async {
    final spy = _Spy();
    await spy.forCategory(_cat('sports'), lang: AppLanguage.en);
    expect(spy.calls.single['method'], 'topHeadlines');
    expect(spy.calls.single['arg'], 'sports');
    expect(spy.calls.single['lang'], AppLanguage.en);
  });

  test('politics em PT chama search(política, pt)', () async {
    final spy = _Spy();
    await spy.forCategory(_cat('politics'), lang: AppLanguage.pt);
    expect(spy.calls.single['method'], 'search');
    expect(spy.calls.single['arg'], 'política');
    expect(spy.calls.single['lang'], AppLanguage.pt);
  });

  test('culture em EN chama search(culture, en)', () async {
    final spy = _Spy();
    await spy.forCategory(_cat('culture'), lang: AppLanguage.en);
    expect(spy.calls.single['method'], 'search');
    expect(spy.calls.single['arg'], 'culture');
    expect(spy.calls.single['lang'], AppLanguage.en);
  });

  test('max é passado', () async {
    final spy = _Spy();
    await spy.forCategory(_cat('health'), lang: AppLanguage.pt, max: 3);
    await spy.forCategory(_cat('culture'), lang: AppLanguage.pt, max: 5);
    expect(spy.calls[0]['max'], 3);
    expect(spy.calls[1]['max'], 5);
  });

  test('topHeadlines e search base lançam UnimplementedError', () {
    final service = NewsService(apiKey: 'k');
    expect(() => service.topHeadlines(lang: AppLanguage.pt),
        throwsA(isA<UnimplementedError>()));
    expect(() => service.search('x', lang: AppLanguage.pt),
        throwsA(isA<UnimplementedError>()));
  });

  test('NewsException guarda mensagem e statusCode', () {
    const e = NewsException('x', statusCode: 429);
    expect(e.message, 'x');
    expect(e.statusCode, 429);
    expect(e.toString(), 'x');
    expect(const NewsException('y').statusCode, isNull);
  });

  test('apiKey e client injetados ficam guardados', () {
    final http.Client client = MockClient((_) async => http.Response('', 200));
    final service = NewsService(client: client, apiKey: 'abc');
    expect(service.apiKey, 'abc');
    expect(service.client, same(client));
  });

  test('close não fecha um cliente injetado', () {
    final c = _ClosingClient();
    NewsService(client: c).close();
    expect(c.closed, isFalse);
  });
}
