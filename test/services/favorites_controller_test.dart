import 'dart:async';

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

/// Repositório que falha sempre ao guardar.
class _FailingRepository extends MemoryFavoritesRepository {
  @override
  Future<void> save(Article article) async {
    throw StateError('falhou');
  }
}

/// Repositório cujo save/load esperam por Completers (simula latência).
class _SlowRepository extends MemoryFavoritesRepository {
  Completer<void>? saveGate;
  Completer<void>? firstLoadGate;
  bool _firstLoad = true;

  @override
  Future<void> save(Article article) async {
    await saveGate?.future;
    await super.save(article);
  }

  @override
  Future<List<Article>> load() async {
    final snapshot = await super.load();
    if (_firstLoad && firstLoadGate != null) {
      _firstLoad = false;
      await firstLoadGate!.future;
      return snapshot; // lista antiga, lida antes do toggle
    }
    return snapshot;
  }
}

void main() {
  final a = _article('a');
  final b = _article('b');
  final c = _article('c');

  test('começa vazio', () {
    final controller = FavoritesController();
    expect(controller.favorites, isEmpty);
    expect(controller.isFavorite('a'), isFalse);
  });

  test('load traz os artigos do repositório e notifica', () async {
    final controller = FavoritesController(
      repository: MemoryFavoritesRepository([a, b]),
    );
    var count = 0;
    controller.addListener(() => count++);
    await controller.load();
    expect(controller.favorites.map((e) => e.id), ['a', 'b']);
    expect(count, 1);
  });

  test('toggle de um novo adiciona, guarda e notifica', () async {
    final repo = MemoryFavoritesRepository();
    final controller = FavoritesController(repository: repo);
    var count = 0;
    controller.addListener(() => count++);
    await controller.toggle(a);
    expect(controller.isFavorite('a'), isTrue);
    expect((await repo.load()).map((e) => e.id), ['a']);
    expect(count, 1);
  });

  test('toggle outra vez remove da lista e do repositório', () async {
    final repo = MemoryFavoritesRepository();
    final controller = FavoritesController(repository: repo);
    await controller.toggle(a);
    await controller.toggle(a);
    expect(controller.isFavorite('a'), isFalse);
    expect(controller.favorites, isEmpty);
    expect(await repo.load(), isEmpty);
  });

  test('remove pelo id remove e notifica', () async {
    final repo = MemoryFavoritesRepository([a, b]);
    final controller = FavoritesController(repository: repo);
    await controller.load();
    var count = 0;
    controller.addListener(() => count++);
    await controller.remove('a');
    expect(controller.favorites.map((e) => e.id), ['b']);
    expect((await repo.load()).map((e) => e.id), ['b']);
    expect(count, 1);
  });

  test('remove de id inexistente não notifica', () async {
    final controller = FavoritesController(
      repository: MemoryFavoritesRepository([a]),
    );
    await controller.load();
    var count = 0;
    controller.addListener(() => count++);
    await controller.remove('x');
    expect(count, 0);
    expect(controller.favorites.length, 1);
  });

  test('favorites não é modificável', () async {
    final controller = FavoritesController(
      repository: MemoryFavoritesRepository([a]),
    );
    await controller.load();
    expect(() => controller.favorites.add(c), throwsUnsupportedError);
  });

  test('erro no save: toggle propaga, lista igual, sem notificar', () async {
    final controller = FavoritesController(repository: _FailingRepository());
    var count = 0;
    controller.addListener(() => count++);
    await expectLater(controller.toggle(a), throwsStateError);
    expect(controller.favorites, isEmpty);
    expect(count, 0);
  });

  test('MemoryFavoritesRepository.save não duplica ids', () async {
    final repo = MemoryFavoritesRepository();
    await repo.save(a);
    await repo.save(a);
    expect((await repo.load()).length, 1);
  });

  test('duplo toque seguido não duplica o favorito', () async {
    final repo = _SlowRepository()..saveGate = Completer<void>();
    final controller = FavoritesController(repository: repo);
    final f1 = controller.toggle(a);
    final f2 = controller.toggle(a);
    repo.saveGate!.complete();
    await Future.wait([f1, f2]);
    expect(controller.favorites.length, 1);
  });

  test('load a meio de um toggle não perde a alteração', () async {
    final repo = _SlowRepository()..firstLoadGate = Completer<void>();
    final controller = FavoritesController(repository: repo);
    final loading = controller.load();
    await controller.toggle(b);
    repo.firstLoadGate!.complete();
    await loading;
    expect(controller.isFavorite(b.id), isTrue);
  });
}
