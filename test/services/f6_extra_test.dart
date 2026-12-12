@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/services/favorites_repository.dart';

Map<String, dynamic> _doc(String id) => {
      'id': id,
      'title': 'Título $id',
      'url': 'https://exemplo.pt/$id',
      'publishedAt': '2026-01-01T00:00:00.000Z',
    };

Set<String> _lista(String regras, String nome) {
  final m = RegExp('$nome\\(\\s*\\[([^\\]]*)\\]').firstMatch(regras)!;
  return RegExp(r'''['"]([^'"]+)['"]''')
      .allMatches(m.group(1)!)
      .map((x) => x.group(1)!)
      .toSet();
}

void main() {
  test('favoritesFromDocs ignora tipos errados e mantém os válidos', () {
    final r = favoritesFromDocs([
      {..._doc('a'), 'title': 42},
      _doc('b'),
      {..._doc('c'), 'publishedAt': 'não é data'},
      {..._doc('d'), 'url': null},
      _doc('e'),
    ]);
    expect(r.map((a) => a.id), ['b', 'e']);
    expect(favoritesFromDocs(const []), isEmpty);
  });

  test('regras: hasAll existe em toMap e opcionais são os anuláveis', () {
    final regras = File('firestore.rules')
        .readAsLinesSync()
        .map((l) => l.replaceFirst(RegExp(r'//.*$'), ''))
        .join('\n');
    final obrigatorias = _lista(regras, 'hasAll');
    final minimo = Article(
      id: 'a',
      title: 't',
      description: '',
      content: '',
      url: 'https://x.pt/a',
      publishedAt: DateTime.utc(2026),
      sourceName: '',
    ).toMap();
    final chaves = minimo.keys.toSet();
    expect(
        obrigatorias.difference({'savedAt'}).difference(chaves), isEmpty);
    final anulaveis = {
      for (final e in minimo.entries)
        if (e.value == null) e.key
    };
    final opcionais = RegExp(r"isOptText\(d,\s*'(\w+)'")
        .allMatches(regras)
        .map((m) => m.group(1)!)
        .toSet();
    expect(opcionais, anulaveis);
    expect(obrigatorias.intersection(anulaveis), isEmpty);
  });

  test('main.dart usa authStateChanges e passa favorites ao UFetchApp', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('authStateChanges()'));
    // F7: aceita outros argumentos depois dos favoritos (ex. settings).
    expect(main, matches(RegExp(r'UFetchApp\(\s*favorites: favorites[,)]')));
    expect(main, contains('FirestoreFavoritesRepository(uid: _uidAnonimo)'));
  });
}
