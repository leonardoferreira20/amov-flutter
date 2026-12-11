// Leem ficheiros do projeto com dart:io; só fazem sentido na VM.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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

void main() {
  test('firestore.rules: só favoritos do dono, sem regra genérica', () {
    final r = _semComentarios(_ler('firestore.rules'));
    expect(RegExp(r'''rules_version\s*=\s*['"]2['"]''').hasMatch(r), isTrue);
    expect(
      RegExp(r'match\s+/users/\{userId\}/favorites/\{favoriteId\}').hasMatch(r),
      isTrue,
    );
    expect(
      RegExp(
        r'request\.auth\s*!=\s*null\s*&&\s*request\.auth\.uid\s*==\s*userId',
      ).hasMatch(r),
      isTrue,
    );
    expect(r.contains('{document=**}'), isFalse);
    expect(RegExp(r'allow[^;]*:\s*if\s+true').hasMatch(r), isFalse);
    // Um só bloco match de dados (além do de /databases).
    expect(RegExp(r'match\s+/').allMatches(r).length, 2);
  });

  test('google-services.json: projeto e package name do U-Fetch', () {
    final j = jsonDecode(
      _ler('android/app/google-services.json'),
    ) as Map<String, dynamic>;
    expect((j['project_info'] as Map)['project_id'], 'u-fetch-f1c93');
    final pacotes = [
      for (final c in j['client'] as List)
        (c['client_info']['android_client_info'] as Map)['package_name'],
    ];
    expect(pacotes, contains('pt.isec.amov.u_fetch'));
  });

  test('gradle aplica o plugin google-services (settings e app)', () {
    final s = _ler('android/settings.gradle.kts');
    final a = _ler('android/app/build.gradle.kts');
    expect(s, contains('com.google.gms.google-services'));
    expect(a, contains('com.google.gms.google-services'));
    // Aplicado no módulo da app; declarado com "apply false" nas settings.
    expect(
      RegExp(r'google-services"\)\s*version\([^)]*\)\s*apply false')
          .hasMatch(s),
      isTrue,
    );
  });

  test('pubspec declara firebase_core, firebase_auth e cloud_firestore', () {
    final p = _ler('pubspec.yaml');
    for (final dep in ['firebase_core', 'firebase_auth', 'cloud_firestore']) {
      expect(
        RegExp('^  $dep: ', multiLine: true).hasMatch(p),
        isTrue,
        reason: 'falta $dep',
      );
    }
  });

  test(
    'main.dart: inicializa o Firebase com as opções e entra como anónimo',
    () {
      final m = _ler('lib/main.dart');
      expect(
        RegExp(
          r'Firebase\.initializeApp\(\s*options:\s*DefaultFirebaseOptions\.currentPlatform',
        ).hasMatch(m),
        isTrue,
      );
      expect(m, contains('signInAnonymously()'));
      expect(m, contains('WidgetsFlutterBinding.ensureInitialized()'));
      expect(m, contains('runApp('));
    },
  );
}
