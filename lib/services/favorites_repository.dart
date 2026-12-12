import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../models/article.dart';

/// Onde os favoritos ficam guardados. F6: Firestore em users/{uid}/favorites/{id}.
abstract class FavoritesRepository {
  Future<List<Article>> load();

  /// Guarda ou substitui pelo [Article.id].
  Future<void> save(Article article);

  Future<void> delete(String id);
}

/// Em memória: para testes e para quando o Firebase não arranca.
class MemoryFavoritesRepository implements FavoritesRepository {
  MemoryFavoritesRepository([List<Article> initial = const []]) {
    for (final article in initial) {
      _items[article.id] = article;
    }
  }

  // Map mantém a ordem de inserção e não duplica ids.
  final Map<String, Article> _items = {};

  @override
  Future<List<Article>> load() async => _items.values.toList();

  @override
  Future<void> save(Article article) async {
    _items[article.id] = article;
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
  }
}

/// Converte documentos do Firestore em artigos, pela ordem recebida.
/// Um documento corrompido é ignorado (só vai para o log).
List<Article> favoritesFromDocs(Iterable<Map<String, dynamic>> docs) {
  final result = <Article>[];
  for (final doc in docs) {
    try {
      result.add(Article.fromMap(doc));
    } on FormatException catch (e) {
      debugPrint('Favorito ignorado (documento inválido): $e');
    }
  }
  return result;
}

/// Favoritos no Cloud Firestore, em users/{uid}/favorites/{id}.
class FirestoreFavoritesRepository implements FavoritesRepository {
  FirestoreFavoritesRepository({
    required this.uid,
    this.firestore,
  });

  /// Campo usado para ordenar; as regras do Firestore validam-no.
  static const savedAtField = 'savedAt';

  /// Devolve o UID do utilizador (espera pela autenticação).
  final Future<String> Function() uid;
  final FirebaseFirestore? firestore;

  // Preguiçoso: só toca no Firebase quando é preciso.
  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  Future<CollectionReference<Map<String, dynamic>>> _collection() async =>
      _db.collection('users').doc(await uid()).collection('favorites');

  @override
  Future<List<Article>> load() async {
    final col = await _collection();
    final snapshot = await col.orderBy(savedAtField).get();
    return favoritesFromDocs(snapshot.docs.map((d) => d.data()));
  }

  @override
  Future<void> save(Article article) async {
    final col = await _collection();
    // Sem esperar pelo servidor: a cache local aplica logo e envia com rede.
    unawaited(col
        .doc(article.id)
        .set({...article.toMap(), savedAtField: FieldValue.serverTimestamp()})
        .catchError((Object e) => debugPrint('Falha ao guardar favorito: $e')));
  }

  @override
  Future<void> delete(String id) async {
    final col = await _collection();
    unawaited(col
        .doc(id)
        .delete()
        .catchError((Object e) => debugPrint('Falha ao apagar favorito: $e')));
  }
}

/// Favoritos partilhados entre ecrãs (detalhe, lista de favoritos).
class FavoritesController extends ChangeNotifier {
  FavoritesController({FavoritesRepository? repository})
      : _repository = repository ?? MemoryFavoritesRepository();

  final FavoritesRepository _repository;
  List<Article> _favorites = [];

  // Conta alterações concluídas; o load repete se mudou durante a leitura.
  int _changes = 0;

  /// Pela ordem em que foram adicionados; lista não modificável.
  List<Article> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String id) => _favorites.any((a) => a.id == id);

  /// Lê do repositório, substitui a lista e notifica.
  Future<void> load() async {
    late List<Article> loaded;
    int version;
    do {
      version = _changes;
      loaded = await _repository.load();
    } while (version != _changes);
    _favorites = List.of(loaded);
    notifyListeners();
  }

  /// Adiciona se não for favorito, remove se for.
  Future<void> toggle(Article article) async {
    if (isFavorite(article.id)) {
      await _repository.delete(article.id);
      _favorites.removeWhere((a) => a.id == article.id);
    } else {
      await _repository.save(article);
      // Duplo toque: outro toggle pode ter acrescentado entretanto.
      if (!isFavorite(article.id)) _favorites.add(article);
    }
    _changes++;
    notifyListeners();
  }

  /// Remove pelo id; se não existir, não notifica.
  Future<void> remove(String id) async {
    if (!isFavorite(id)) return;
    await _repository.delete(id);
    _favorites.removeWhere((a) => a.id == id);
    _changes++;
    notifyListeners();
  }
}
