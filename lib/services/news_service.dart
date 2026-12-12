import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';
import '../models/news_category.dart';
import '../utils/i18n.dart';

/// Erro ao obter notícias, com mensagem para mostrar ao utilizador.
class NewsException implements Exception {
  const NewsException(this.message, {this.statusCode});

  final String message;

  /// Código HTTP, quando existe (401/403/429/5xx…).
  final int? statusCode;

  @override
  String toString() => message;
}

/// Acesso à GNews v4 (parâmetro apikey; a chave vem de --dart-define-from-file,
/// D80). Contrato da F2: a F3 implementa
/// topHeadlines e search. Nos testes/ecrãs usa-se um serviço falso:
/// `class FakeNews extends NewsService { @override ... }`.
class NewsService {
  /// [now] e [delay] são injetáveis para os testes não esperarem 1 s a sério.
  NewsService({
    http.Client? client,
    String? apiKey,
    DateTime Function()? now,
    Future<void> Function(Duration)? delay,
    this.timeout = const Duration(seconds: 15),
  }) : client = client ?? http.Client(),
       _ownsClient = client == null,
       apiKey = apiKey ?? const String.fromEnvironment('GNEWS_API_KEY'),
       _now = now ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed;

  final http.Client client;
  final String apiKey;
  final bool _ownsClient;
  final Duration timeout;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _delay;

  static const _host = 'gnews.io';
  static const _gap = Duration(seconds: 1);

  /// Instante a partir do qual o próximo pedido pode sair (limite 1/s).
  DateTime? _nextSlot;

  /// Reserva já (sem await) o próximo slot, por isso pedidos simultâneos
  /// ficam espaçados.
  Future<void> _throttle() {
    final t = _now();
    final slot = (_nextSlot != null && _nextSlot!.isAfter(t)) ? _nextSlot! : t;
    _nextSlot = slot.add(_gap);
    final wait = slot.difference(t);
    return wait > Duration.zero ? _delay(wait) : Future<void>.value();
  }

  Future<List<Article>> _get(String path, Map<String, String> params) async {
    if (apiKey.isEmpty) {
      throw NewsException(
        tr(
          'Falta a chave da GNews (GNEWS_API_KEY).',
          'The GNews API key (GNEWS_API_KEY) is missing.',
        ),
      );
    }
    await _throttle();
    final http.Response res;
    try {
      res = await client
          .get(Uri.https(_host, '/api/v4/$path', {...params, 'apikey': apiKey}))
          .timeout(timeout);
    } on TimeoutException {
      throw NewsException(
        tr(
          'O pedido demorou demasiado. Tente de novo.',
          'The request timed out. Try again.',
        ),
      );
    } catch (_) {
      throw NewsException(
        tr(
          'Sem ligação à internet. Verifique a rede e tente de novo.',
          'No internet connection. Check your network and try again.',
        ),
      );
    }
    final code = res.statusCode;
    if (code == 401 || code == 403) {
      throw NewsException(
        tr(
          'Chave da GNews inválida ou quota diária esgotada.',
          'GNews key invalid or daily quota exhausted.',
        ),
        statusCode: code,
      );
    }
    if (code == 429) {
      throw NewsException(
        tr(
          'Demasiados pedidos. Espere um momento e tente de novo.',
          'Too many requests. Wait a moment and try again.',
        ),
        statusCode: code,
      );
    }
    if (code >= 500) {
      throw NewsException(
        tr(
          'O servidor da GNews está indisponível. Tente mais tarde.',
          'The GNews server is unavailable. Try again later.',
        ),
        statusCode: code,
      );
    }
    if (code != 200) {
      throw NewsException(
        tr(
          'Erro inesperado da GNews ($code).',
          'Unexpected GNews error ($code).',
        ),
        statusCode: code,
      );
    }
    final invalid = NewsException(
      tr('Resposta inválida da GNews.', 'Invalid response from GNews.'),
    );
    final List raw;
    try {
      final json =
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      raw = json['articles'] as List;
    } catch (_) {
      throw invalid;
    }
    // Artigos individuais inválidos são ignorados; só falha se nenhum serve.
    final articles = <Article>[];
    for (final a in raw) {
      try {
        articles.add(Article.fromGNews(a as Map<String, dynamic>));
      } catch (_) {}
    }
    if (raw.isNotEmpty && articles.isEmpty) throw invalid;
    return articles;
  }

  /// Fecha o cliente só se foi criado por este serviço.
  void close() {
    if (_ownsClient) client.close();
  }

  /// Top-headlines de uma categoria da GNews (`general` = destaques da Home).
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) => _get('top-headlines', {
    'category': category,
    'lang': lang.code,
    // GNews não tem country "en": inglês → Estados Unidos.
    'country': lang == AppLanguage.pt ? 'pt' : 'us',
    'max': '$max',
  });

  /// Pesquisa por palavra.
  Future<List<Article>> search(
    String query, {
    required AppLanguage lang,
    int max = 10,
  }) => _get('search', {'q': query, 'lang': lang.code, 'max': '$max'});

  /// Notícias de uma categoria local: top-headlines da categoria GNews ou
  /// pesquisa pelo termo do idioma (D20).
  Future<List<Article>> forCategory(
    NewsCategory category, {
    required AppLanguage lang,
    int max = 10,
  }) {
    final gnews = category.gnewsCategory;
    if (gnews != null) {
      return topHeadlines(category: gnews, lang: lang, max: max);
    }
    return search(category.searchTerm(lang)!, lang: lang, max: max);
  }
}
