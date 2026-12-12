import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

http.Response _ok(List<Map<String, dynamic>> articles) => http.Response.bytes(
  utf8.encode(
    jsonEncode({'totalArticles': articles.length, 'articles': articles}),
  ),
  200,
);

NewsService _svc(
  MockClientHandler h, {
  String key = 'k',
  List<Duration>? waits,
}) => NewsService(
  client: MockClient(h),
  apiKey: key,
  now: () => DateTime(2026),
  delay: (d) async => waits?.add(d),
);

class _CloseSpy extends http.BaseClient {
  bool closed = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnimplementedError();
  @override
  void close() => closed = true;
}

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  test('forCategory: categoria GNews -> top-headlines com category e max por defeito', () async {
    late http.Request req;
    final s = _svc((r) async {
      req = r;
      return _ok([]);
    });
    final sports = newsCategories.firstWhere((c) => c.id == 'sports');
    await s.forCategory(sports, lang: AppLanguage.pt);
    expect(req.url.path, '/api/v4/top-headlines');
    expect(req.url.queryParameters['category'], 'sports');
    expect(req.url.queryParameters['max'], '10');
  });

  test('forCategory: Política/Cultura -> search com termo do idioma', () async {
    final reqs = <http.Request>[];
    final s = _svc((r) async {
      reqs.add(r);
      return _ok([]);
    });
    final politics = newsCategories.firstWhere((c) => c.id == 'politics');
    await s.forCategory(politics, lang: AppLanguage.pt);
    await s.forCategory(politics, lang: AppLanguage.en, max: 4);
    expect(reqs[0].url.path, '/api/v4/search');
    expect(reqs[0].url.queryParameters['q'], 'política');
    expect(reqs[0].url.queryParameters['lang'], 'pt');
    expect(reqs[1].url.queryParameters['q'], 'politics');
    expect(reqs[1].url.queryParameters['lang'], 'en');
    expect(reqs[1].url.queryParameters['max'], '4');
  });

  test('search e topHeadlines: max por defeito = 10', () async {
    final reqs = <http.Request>[];
    final s = _svc((r) async {
      reqs.add(r);
      return _ok([]);
    });
    await s.search('x', lang: AppLanguage.pt);
    await s.topHeadlines(lang: AppLanguage.pt);
    expect(reqs.map((r) => r.url.queryParameters['max']), ['10', '10']);
    expect(reqs[1].url.queryParameters['category'], 'general');
  });

  test('200 com articles vazio devolve lista vazia (sem erro)', () async {
    final list = await _svc((_) async => _ok([]))
        .topHeadlines(lang: AppLanguage.pt);
    expect(list, isEmpty);
  });

  test('corpo UTF-8 sem charset no header mantém acentos', () async {
    final list = await _svc(
      (_) async => _ok([
        {
          'title': 'Ação: coração, çã é ü — 日本',
          'url': 'https://x.pt/a',
          'publishedAt': '2026-12-01T10:00:00Z',
        },
      ]),
    ).search('ação', lang: AppLanguage.pt);
    expect(list.single.title, 'Ação: coração, çã é ü — 日本');
  });

  test(
    'artigo só com campos obrigatórios: opcionais ficam vazios/null',
    () async {
      final list = await _svc(
        (_) async => _ok([
          {
            'title': 'T',
            'url': 'https://x.pt/b',
            'publishedAt': '2026-12-01T10:00:00Z',
            'image': null,
            'source': null,
          },
        ]),
      ).topHeadlines(lang: AppLanguage.en);
      final a = list.single;
      expect(a.description, '');
      expect(a.image, isNull);
      expect(a.sourceName, '');
    },
  );

  test('query com caracteres especiais chega intacta ao servidor', () async {
    const q = 'C&A #1 + 100% "açaí"?x=y/z';
    late http.Request req;
    await _svc((r) async {
      req = r;
      return _ok([]);
    }).search(q, lang: AppLanguage.pt);
    expect(req.url.queryParameters['q'], q);
    expect(
      req.url.queryParameters.keys,
      containsAll(['q', 'lang', 'max', 'apikey']),
    );
    expect(req.url.queryParameters.length, 4);
  });

  test('close(): cliente injetado não é fechado; o próprio fecha sem erro', () {
    final spy = _CloseSpy();
    NewsService(client: spy, apiKey: 'k').close();
    expect(spy.closed, isFalse);
    NewsService(apiKey: 'k').close();
  });

  test('statusCode: null em rede/JSON/sem chave; 404 e 400 -> erro inesperado com código', () async {
    Future<NewsException> catchIt(
      MockClientHandler h, {
      String key = 'k',
    }) async {
      try {
        await _svc(h, key: key).topHeadlines(lang: AppLanguage.pt);
      } on NewsException catch (e) {
        return e;
      }
      fail('devia lançar');
    }

    expect(
      (await catchIt((_) async => throw Exception('x'))).statusCode,
      isNull,
    );
    expect(
      (await catchIt((_) async => http.Response('{', 200))).statusCode,
      isNull,
    );
    expect((await catchIt((_) async => _ok([]), key: '')).statusCode, isNull);
    for (final code in [400, 404]) {
      final e = await catchIt((_) async => http.Response('', code));
      expect(e.statusCode, code);
      expect(e.message, contains('$code'));
    }
  });

  test(
    'mensagens PT vs EN para cada erro e sem pedido quando falta a chave',
    () async {
      Future<String> msg(MockClientHandler h, {String key = 'k'}) async {
        try {
          await _svc(h, key: key).topHeadlines(lang: AppLanguage.pt);
        } on NewsException catch (e) {
          return e.toString();
        }
        fail('devia lançar');
      }

      final handlers = <String, MockClientHandler>{
        'net': (_) async => throw http.ClientException('x'),
        '401': (_) async => http.Response('', 401),
        '429': (_) async => http.Response('', 429),
        '500': (_) async => http.Response('', 500),
        'json': (_) async => http.Response('nope', 200),
      };
      for (final e in handlers.entries) {
        appLanguage = AppLanguage.pt;
        final pt = await msg(e.value);
        appLanguage = AppLanguage.en;
        final en = await msg(e.value);
        expect(pt, isNot(en), reason: e.key);
      }
      appLanguage = AppLanguage.en;
      expect(await msg((_) async => _ok([]), key: ''), contains('missing'));
      appLanguage = AppLanguage.pt;
      expect(await msg((_) async => _ok([]), key: ''), contains('Falta'));
    },
  );
}
