// Estes testes simulam a plataforma com debugDefaultTargetPlatformOverride,
// o que só faz sentido fora da web (em Chrome kIsWeb é sempre true).
@TestOn('vm')
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/firebase_options.dart';
import 'package:u_fetch/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'web e android: projeto u-fetch-f1c93 e campos obrigatórios preenchidos',
    () {
      for (final o in [
        DefaultFirebaseOptions.web,
        DefaultFirebaseOptions.android,
      ]) {
        expect(o.projectId, 'u-fetch-f1c93');
        expect(o.apiKey, isNotEmpty);
        expect(o.appId, isNotEmpty);
        expect(o.messagingSenderId, isNotEmpty);
      }
    },
  );

  test(
    'appId distingue android e web e partilham o mesmo número de projeto',
    () {
      expect(DefaultFirebaseOptions.android.appId, contains(':android:'));
      expect(DefaultFirebaseOptions.web.appId, contains(':web:'));
      expect(
        DefaultFirebaseOptions.android.messagingSenderId,
        DefaultFirebaseOptions.web.messagingSenderId,
      );
    },
  );

  test(
    'currentPlatform devolve as opções android quando a plataforma é android',
    () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      // Em testes de VM kIsWeb é false.
      expect(
        DefaultFirebaseOptions.currentPlatform,
        DefaultFirebaseOptions.android,
      );
    },
  );

  test(
    'currentPlatform lança UnsupportedError em plataformas não configuradas',
    () {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      for (final p in [
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        debugDefaultTargetPlatformOverride = p;
        expect(
          () => DefaultFirebaseOptions.currentPlatform,
          throwsA(isA<UnsupportedError>()),
          reason: '$p',
        );
      }
    },
  );

  testWidgets('UFetchApp monta sem Firebase inicializado', (tester) async {
    await tester.pumpWidget(const UFetchApp());
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('U-Fetch'), findsWidgets);
  });
}
