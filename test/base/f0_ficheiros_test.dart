// Estes testes leem ficheiros do projeto com dart:io; só fazem sentido na VM
// (não correm na web).
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Sobe a partir de [Directory.current] até achar o pubspec.yaml do U-Fetch.
Directory _raiz() {
  var dir = Directory.current.absolute;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        RegExp(r'^name:\s*u_fetch\s*$', multiLine: true)
            .hasMatch(pubspec.readAsStringSync())) {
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

void main() {
  test('manifesto Android: label U-Fetch e permissão INTERNET', () {
    final m = _ler('android/app/src/main/AndroidManifest.xml');
    expect(RegExp(r'android:label\s*=\s*"U-Fetch"').hasMatch(m), isTrue);
    expect(
      RegExp(r'<uses-permission[^>]*android\.permission\.INTERNET')
          .hasMatch(m),
      isTrue,
    );
  });

  test('manifesto Android: queries VIEW https/http e PROCESS_TEXT', () {
    final m = _ler('android/app/src/main/AndroidManifest.xml');
    final queries = RegExp(r'<queries>[\s\S]*</queries>').firstMatch(m);
    expect(queries, isNotNull);
    final q = queries!.group(0)!;
    expect(q, contains('android.intent.action.VIEW'));
    expect(RegExp(r'android:scheme\s*=\s*"https"').hasMatch(q), isTrue);
    expect(RegExp(r'android:scheme\s*=\s*"http"').hasMatch(q), isTrue);
    expect(q, contains('android.intent.action.PROCESS_TEXT'));
  });

  test('pubspec declara http, shared_preferences, url_launcher e material_ui',
      () {
    final p = _ler('pubspec.yaml');
    for (final dep in [
      'http',
      'shared_preferences',
      'url_launcher',
      'material_ui'
    ]) {
      expect(RegExp('^  $dep: ', multiLine: true).hasMatch(p), isTrue,
          reason: 'falta $dep');
    }
  });

  test('lib/ não importa flutter/material.dart, flutter_localizations nem dart:io',
      () {
    final proibidos = <String, RegExp>{
      'dart:io': RegExp(r'''(import|export)\s+['"]dart:io['"]'''),
      'flutter/material.dart': RegExp(
          r'''(import|export)\s+['"]package:flutter/material\.dart['"]'''),
      'flutter_localizations': RegExp(
          r'''(import|export)\s+['"]package:flutter_localizations/'''),
    };
    final files = Directory('${_raiz().path}/lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    expect(files, isNotEmpty);
    for (final f in files) {
      final s = f.readAsStringSync();
      proibidos.forEach((nome, re) {
        expect(re.hasMatch(s), isFalse, reason: '${f.path} importa $nome');
      });
    }
  });

  test('existem as pastas de código de lib/', () {
    for (final d in ['models', 'screens', 'services', 'utils', 'widgets']) {
      expect(Directory('${_raiz().path}/lib/$d').existsSync(), isTrue,
          reason: d);
    }
  });
}
