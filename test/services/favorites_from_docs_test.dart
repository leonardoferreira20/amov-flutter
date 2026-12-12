import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/services/favorites_repository.dart';

Article _article(String id) => Article(
      id: id,
      title: 'Título $id',
      description: 'Descrição $id',
      content: 'Conteúdo $id',
      url: 'https://exemplo.pt/$id',
      publishedAt: DateTime.utc(2026, 1, 1),
      sourceName: 'Fonte',
    );

void main() {
  test('lista vazia dá lista vazia', () {
    expect(favoritesFromDocs(const []), isEmpty);
  });

  test('documentos válidos mantêm a ordem e os campos', () {
    final result = favoritesFromDocs([
      _article('b').toMap(),
      _article('a').toMap(),
    ]);
    expect(result.map((x) => x.id), ['b', 'a']);
    expect(result.first.title, 'Título b');
    expect(result.first.url, 'https://exemplo.pt/b');
    expect(result.first.sourceName, 'Fonte');
  });

  test('documentos corrompidos são ignorados', () {
    final noTitle = _article('x').toMap()..remove('title');
    final noUrl = _article('y').toMap()..remove('url');
    final badDate = _article('z').toMap()..['publishedAt'] = 'não é data';
    final result = favoritesFromDocs([
      _article('a').toMap(),
      noTitle,
      noUrl,
      badDate,
      _article('b').toMap(),
    ]);
    expect(result.map((x) => x.id), ['a', 'b']);
  });

  test('campo extra savedAt é ignorado', () {
    final doc = <String, dynamic>{
      ..._article('a').toMap(),
      FirestoreFavoritesRepository.savedAtField: Timestamp(1, 0),
    };
    final result = favoritesFromDocs([doc]);
    expect(result.single.id, 'a');
    expect(result.single.title, _article('a').title);
  });

  test('FirestoreFavoritesRepository cria-se sem Firebase inicializado', () {
    expect(() => FirestoreFavoritesRepository(uid: () async => 'u'),
        returnsNormally);
  });
}
