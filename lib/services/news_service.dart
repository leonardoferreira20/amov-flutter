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

/// Acesso à GNews v4 (header X-Api-Key). Contrato da F2: a F3 implementa
/// topHeadlines e search. Nos testes/ecrãs usa-se um serviço falso:
/// `class FakeNews extends NewsService { @override ... }`.
class NewsService {
  NewsService({http.Client? client, String? apiKey})
      : client = client ?? http.Client(),
        _ownsClient = client == null,
        apiKey = apiKey ?? const String.fromEnvironment('GNEWS_API_KEY');

  final http.Client client;
  final String apiKey;
  final bool _ownsClient;

  /// Fecha o cliente só se foi criado por este serviço.
  void close() {
    if (_ownsClient) client.close();
  }

  /// Top-headlines de uma categoria da GNews (`general` = destaques da Home).
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) =>
      throw UnimplementedError('F3: NewsService.topHeadlines');

  /// Pesquisa por palavra.
  Future<List<Article>> search(
    String query, {
    required AppLanguage lang,
    int max = 10,
  }) =>
      throw UnimplementedError('F3: NewsService.search');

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
