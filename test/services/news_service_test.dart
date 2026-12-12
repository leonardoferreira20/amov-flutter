import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

const _body = {
  'totalArticles': 1,
  'articles': [
    {
      'id': 'a1',
      'title': 'Título',
      'description': 'Desc',
      'content': 'Conteúdo',
      'url': 'https://x.pt/1',
      'image': 'https://x.pt/1.jpg',
      'publishedAt': '2026-12-01T10:00:00Z',
      'source': {'name': 'Fonte', 'url': 'https://x.pt'},
    },
  ],
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

NewsService _service(
  MockClientHandler handler, {
  String key = 'k',
  List<Duration>? waits,
  DateTime Function()? now,
  Duration timeout = const Duration(seconds: 15),
}) => NewsService(
  timeout: timeout,
  client: MockClient(handler),
  apiKey: key,
  now: now ?? DateTime.now,
  delay: (d) async => waits?.add(d),
);

Future<void> _expectError(
  Future<Object?> Function(NewsService s) call,
  MockClientHandler handler, {
  int? status,
  String key = 'k',
}) async {
  try {
    await call(_service(handler, key: key));
    fail('devia lançar NewsException');
  } on NewsException catch (e) {
    expect(e.message, isNotEmpty);
    expect(e.statusCode, status);
  }
}

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  test('topHeadlines: sucesso e parâmetros de autenticação', () async {
    late http.Request req;
    final s = _service((r) async {
      req = r;
      return _json(_body);
    });
    final list = await s.topHeadlines(
      category: 'sports',
      lang: AppLanguage.en,
      max: 5,
    );
    expect(list.single.title, 'Título');
    expect(list.single.sourceName, 'Fonte');
    expect(req.url.path, '/api/v4/top-headlines');
    expect(req.url.queryParameters['category'], 'sports');
    expect(req.url.queryParameters['lang'], 'en');
    expect(req.url.queryParameters['country'], 'us');
    expect(req.url.queryParameters['max'], '5');
    expect(req.url.queryParameters['apikey'], 'k');
    expect(req.headers.containsKey('X-Api-Key'), isFalse);
  });

  test('topHeadlines em PT usa country pt', () async {
    late http.Request req;
    await _service((r) async {
      req = r;
      return _json(_body);
    }).topHeadlines(lang: AppLanguage.pt);
    expect(req.url.queryParameters['lang'], 'pt');
    expect(req.url.queryParameters['country'], 'pt');
  });

  test('search: sucesso, q e lang', () async {
    late http.Request req;
    final list = await _service((r) async {
      req = r;
      return _json(_body);
    }).search('política & mais', lang: AppLanguage.pt, max: 3);
    expect(list, hasLength(1));
    expect(req.url.path, '/api/v4/search');
    expect(req.url.queryParameters['q'], 'política & mais');
    expect(req.url.queryParameters['lang'], 'pt');
    expect(req.url.queryParameters['max'], '3');
    expect(req.url.queryParameters['apikey'], 'k');
    expect(req.headers.containsKey('X-Api-Key'), isFalse);
  });

  test('sem chave: NewsException e nenhum pedido', () async {
    var calls = 0;
    final s = _service((_) async {
      calls++;
      return _json(_body);
    }, key: '');
    expect(
      () => s.topHeadlines(lang: AppLanguage.pt),
      throwsA(isA<NewsException>()),
    );
    expect(calls, 0);
  });

  test('sem internet', () async {
    await _expectError(
      (s) => s.topHeadlines(lang: AppLanguage.pt),
      (_) async => throw http.ClientException('sem rede'),
    );
  });

  for (final code in [401, 403, 429, 500, 503]) {
    test('HTTP $code', () async {
      await _expectError(
        (s) => s.search('x', lang: AppLanguage.en),
        (_) async => _json({
          'errors': ['x'],
        }, code),
        status: code,
      );
    });
  }

  test('JSON inválido', () async {
    await _expectError(
      (s) => s.topHeadlines(lang: AppLanguage.pt),
      (_) async => http.Response('<html>', 200),
    );
  });

  test('JSON sem articles ou com artigo incompleto', () async {
    await _expectError(
      (s) => s.topHeadlines(lang: AppLanguage.pt),
      (_) async => _json({'foo': 1}),
    );
    await _expectError(
      (s) => s.topHeadlines(lang: AppLanguage.pt),
      (_) async => _json({
        'articles': [
          {'url': 'u'},
        ],
      }),
    );
  });

  test('lista mista: ignora o artigo inválido e devolve os válidos', () async {
    final ok = (_body['articles'] as List).single as Map<String, dynamic>;
    final list = await _service(
      (_) async => _json({
        'articles': [
          ok,
          {'url': 'u'},
          {...ok, 'id': 'a2', 'title': 'Outro'},
        ],
      }),
    ).topHeadlines(lang: AppLanguage.pt);
    expect(list.map((a) => a.title), ['Título', 'Outro']);
  });

  test('todos os artigos inválidos: NewsException', () async {
    await _expectError(
      (s) => s.topHeadlines(lang: AppLanguage.pt),
      (_) async => _json({
        'articles': [
          {'url': 'u'},
          {'title': 't'},
        ],
      }),
    );
  });

  test('articles vazio: lista vazia', () async {
    final list = await _service((_) async => _json({'articles': []}))
        .topHeadlines(lang: AppLanguage.pt);
    expect(list, isEmpty);
  });

  test('timeout: NewsException sem statusCode', () async {
    final s = _service(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 20),
    );
    try {
      await s.topHeadlines(lang: AppLanguage.pt);
      fail('devia lançar NewsException');
    } on NewsException catch (e) {
      expect(e.message, contains('demorou demasiado'));
      expect(e.statusCode, isNull);
    }
  });

  test('mensagem de erro segue o idioma', () async {
    appLanguage = AppLanguage.en;
    try {
      await _service((_) async => _json({}, 429))
          .topHeadlines(lang: AppLanguage.en);
      fail('devia lançar');
    } on NewsException catch (e) {
      expect(e.message, contains('requests'));
    }
  });

  test('limite de 1 pedido/s: segundo pedido espera', () async {
    final waits = <Duration>[];
    var t = DateTime(2026);
    final s = _service((_) async => _json(_body), waits: waits, now: () => t);
    await s.topHeadlines(lang: AppLanguage.pt);
    expect(waits, isEmpty);
    t = t.add(const Duration(milliseconds: 300));
    await s.search('x', lang: AppLanguage.pt);
    expect(waits, [const Duration(milliseconds: 700)]);
    t = t.add(const Duration(seconds: 2));
    await s.search('y', lang: AppLanguage.pt);
    expect(waits, hasLength(1));
  });

  test('pedidos simultâneos são espaçados', () async {
    final waits = <Duration>[];
    final s = _service(
      (_) async => _json(_body),
      waits: waits,
      now: () => DateTime(2026),
    );
    await Future.wait([
      s.topHeadlines(lang: AppLanguage.pt),
      s.topHeadlines(lang: AppLanguage.pt),
      s.topHeadlines(lang: AppLanguage.pt),
    ]);
    expect(waits, [const Duration(seconds: 1), const Duration(seconds: 2)]);
  });
}
