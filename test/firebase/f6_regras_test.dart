// Lê firestore.rules com dart:io; só faz sentido na VM.
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/services/favorites_repository.dart';

Directory _raiz() {
  var dir = Directory.current.absolute;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        RegExp(
          r'^name:\s*u_fetch\s*$',
          multiLine: true,
        ).hasMatch(pubspec.readAsStringSync())) {
      return dir;
    }
    final pai = dir.parent;
    if (pai.path == dir.path) {
      throw StateError('Raiz do projeto u_fetch não encontrada');
    }
    dir = pai;
  }
}

String _ler(String relativo) =>
    File('${_raiz().path}/$relativo').readAsStringSync();

/// Remove comentários `//` para não validar texto que está só em comentários.
String _semComentarios(String s) =>
    s.split('\n').map((l) => l.replaceFirst(RegExp(r'//.*$'), '')).join('\n');

String _regras() => _semComentarios(_ler('firestore.rules'));

void main() {
  test('hasOnly cobre todas as chaves de Article.toMap() e savedAt', () {
    final r = _regras();
    final m = RegExp(r'hasOnly\(\s*\[([^\]]*)\]').firstMatch(r);
    expect(m, isNotNull, reason: 'falta d.keys().hasOnly([...])');
    final permitidas = RegExp(
      r'''['"]([^'"]+)['"]''',
    ).allMatches(m!.group(1)!).map((x) => x.group(1)!).toSet();

    final artigo = Article(
      id: 'a1',
      title: 'Título',
      description: 'd',
      content: 'c',
      url: 'https://exemplo.pt/a',
      publishedAt: DateTime.utc(2026, 1, 1),
      sourceName: 'Fonte',
    );
    final chaves = {
      ...artigo.toMap().keys,
      FirestoreFavoritesRepository.savedAtField,
    };
    expect(permitidas, chaves);
  });

  test('create/update validam; read/delete sem validação; sem write genérico',
      () {
    final r = _regras();
    expect(
      RegExp(
        r'allow\s+create\s*,\s*update\s*:\s*if[^;]*'
        r'validFavorite\(\s*request\.resource\.data\s*,\s*favoriteId\s*\)\s*;',
      ).hasMatch(r),
      isTrue,
    );
    final leitura = RegExp(
      r'allow\s+read\s*,\s*delete\s*:\s*if([^;]*);',
    ).firstMatch(r);
    expect(leitura, isNotNull);
    expect(leitura!.group(1), isNot(contains('validFavorite')));
    expect(RegExp(r'allow\s+(read\s*,\s*)?write\b').hasMatch(r), isFalse);
  });

  test('savedAt é comparado com request.time', () {
    expect(
      RegExp(r'savedAt\s*==\s*request\.time').hasMatch(_regras()),
      isTrue,
    );
  });
}
