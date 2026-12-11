/// Notícia da GNews v4. A GNews não tem autor: mostra-se [sourceName].
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.url,
    this.image,
    required this.publishedAt,
    required this.sourceName,
    this.sourceUrl,
    this.lang,
  });

  /// Id do documento no Firestore: o da GNews ou o url codificado (sem '/').
  final String id;
  final String title;
  final String description;
  final String content;
  final String url;
  final String? image;
  final DateTime publishedAt;
  final String sourceName;
  final String? sourceUrl;
  final String? lang;

  /// Um elemento de `articles` da resposta da GNews.
  /// Lança [FormatException] se faltar título, url ou publishedAt válido.
  factory Article.fromGNews(Map<String, dynamic> json) {
    final title = _text(json['title']);
    if (title == null) throw const FormatException('Notícia sem título');
    final url = _text(json['url']);
    if (url == null) throw const FormatException('Notícia sem url');
    final published = _text(json['publishedAt']);
    if (published == null) {
      throw const FormatException('Notícia sem publishedAt');
    }
    final publishedAt = DateTime.parse(published).toUtc();

    final source = json['source'];
    final sourceMap = source is Map ? source : const {};

    return Article(
      id: _text(json['id']) ?? Uri.encodeComponent(url),
      title: title,
      description: _text(json['description']) ?? '',
      content: _text(json['content']) ?? '',
      url: url,
      image: _text(json['image']),
      publishedAt: publishedAt,
      sourceName: _text(sourceMap['name']) ?? '',
      sourceUrl: _text(sourceMap['url']),
      lang: _text(json['lang']),
    );
  }

  /// Para o Firestore: só String/null; publishedAt em ISO-8601 UTC.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'url': url,
        'image': image,
        'publishedAt': publishedAt.toUtc().toIso8601String(),
        'sourceName': sourceName,
        'sourceUrl': sourceUrl,
        'lang': lang,
      };

  factory Article.fromMap(Map<String, dynamic> map) {
    final url = _text(map['url']);
    final title = _text(map['title']);
    final published = _text(map['publishedAt']);
    if (url == null || title == null || published == null) {
      throw const FormatException('Notícia guardada incompleta');
    }
    return Article(
      id: _text(map['id']) ?? Uri.encodeComponent(url),
      title: title,
      description: _text(map['description']) ?? '',
      content: _text(map['content']) ?? '',
      url: url,
      image: _text(map['image']),
      publishedAt: DateTime.parse(published).toUtc(),
      sourceName: _text(map['sourceName']) ?? '',
      sourceUrl: _text(map['sourceUrl']),
      lang: _text(map['lang']),
    );
  }

  /// String não vazia ou null.
  static String? _text(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return value;
  }
}
