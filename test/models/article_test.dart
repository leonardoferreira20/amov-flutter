import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';

Map<String, dynamic> _json() => {
      'id': 'f6a1b2c3d4e5f60718293a4b5c6d7e8f',
      'title': 'Título da notícia',
      'description': 'Resumo curto.',
      'content': 'Primeiras linhas do conteúdo... [1520 chars]',
      'url': 'https://exemplo.pt/noticia',
      'image': 'https://exemplo.pt/img.jpg',
      'publishedAt': '2026-12-10T09:30:00Z',
      'lang': 'pt',
      'source': {
        'id': 'abc123',
        'name': 'Jornal Exemplo',
        'url': 'https://exemplo.pt',
        'country': 'pt',
      },
    };

void main() {
  test('lê todos os campos do exemplo da GNews', () {
    final a = Article.fromGNews(_json());
    expect(a.id, 'f6a1b2c3d4e5f60718293a4b5c6d7e8f');
    expect(a.title, 'Título da notícia');
    expect(a.description, 'Resumo curto.');
    expect(a.content, startsWith('Primeiras linhas'));
    expect(a.url, 'https://exemplo.pt/noticia');
    expect(a.image, 'https://exemplo.pt/img.jpg');
    expect(a.publishedAt, DateTime.utc(2026, 12, 10, 9, 30));
    expect(a.publishedAt.isUtc, isTrue);
    expect(a.sourceName, 'Jornal Exemplo');
    expect(a.sourceUrl, 'https://exemplo.pt');
    expect(a.lang, 'pt');
  });

  test('image é null quando falta ou é vazia', () {
    final semImagem = _json()..remove('image');
    expect(Article.fromGNews(semImagem).image, isNull);
    final vazia = _json()..['image'] = '';
    expect(Article.fromGNews(vazia).image, isNull);
  });

  test('description, content e sourceName vazios quando faltam', () {
    final j = _json()
      ..remove('description')
      ..remove('content')
      ..remove('source');
    final a = Article.fromGNews(j);
    expect(a.description, '');
    expect(a.content, '');
    expect(a.sourceName, '');
    expect(a.sourceUrl, isNull);
  });

  test('id cai no url codificado quando falta ou é vazio', () {
    final esperado = Uri.encodeComponent('https://exemplo.pt/noticia');
    final semId = _json()..remove('id');
    expect(Article.fromGNews(semId).id, esperado);
    expect(Article.fromGNews(semId).id, isNot(contains('/')));
    final idVazio = _json()..['id'] = '';
    expect(Article.fromGNews(idVazio).id, esperado);
  });

  test('FormatException sem título', () {
    expect(() => Article.fromGNews(_json()..remove('title')),
        throwsFormatException);
    expect(() => Article.fromGNews(_json()..['title'] = ''),
        throwsFormatException);
  });

  test('FormatException sem url', () {
    expect(() => Article.fromGNews(_json()..remove('url')),
        throwsFormatException);
  });

  test('FormatException com publishedAt em falta ou inválido', () {
    expect(() => Article.fromGNews(_json()..remove('publishedAt')),
        throwsFormatException);
    expect(() => Article.fromGNews(_json()..['publishedAt'] = 'ontem'),
        throwsFormatException);
  });

  test('toMap/fromMap: ida e volta e publishedAt como String', () {
    final a = Article.fromGNews(_json());
    final map = a.toMap();
    expect(map['publishedAt'], isA<String>());
    expect(map['publishedAt'], '2026-12-10T09:30:00.000Z');
    expect(Article.fromMap(map).toMap(), map);
  });
}
