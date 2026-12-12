@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

NewsCategory _cat(String id) => newsCategories.firstWhere((c) => c.id == id);

class _FailingListStorage extends MemorySettingsStorage {
  _FailingListStorage({super.strings});
  @override
  Future<List<String>?> getStringList(String key) async =>
      throw StateError('lista ilegível');
}

class _FailingWriteStorage extends MemorySettingsStorage {
  @override
  Future<void> setStringList(String key, List<String> value) async =>
      throw StateError('disco cheio');
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  test('F7-T1: idioma lê bem e a lista falha -> EN e tudo visível', () async {
    final s = SettingsController(
      storage: _FailingListStorage(strings: {'language': 'en'}),
    );
    await s.load();
    expect(s.language, AppLanguage.en);
    expect(s.visibleCategories.length, newsCategories.length);
  });

  test('F7-T2: hiddenCategories gravado pela ordem de newsCategories',
      () async {
    final storage = MemorySettingsStorage();
    final s = SettingsController(storage: storage);
    await s.setVisible(_cat('culture'), false);
    await s.setVisible(_cat('general'), false);
    await s.setVisible(_cat('politics'), false);
    final order = newsCategories.map((c) => c.id).toList();
    final saved = (await storage.getStringList('hiddenCategories'))!;
    expect(saved.toSet(), {'culture', 'general', 'politics'});
    expect(saved, [for (final id in order) if (saved.contains(id)) id]);
  });

  test('F7-T3: load() repetido sem mudanças não notifica; com mudanças sim',
      () async {
    final storage = MemorySettingsStorage(
      strings: {'language': 'en'},
      lists: {'hiddenCategories': ['sports']},
    );
    final s = SettingsController(storage: storage);
    var n = 0;
    s.addListener(() => n++);
    await s.load();
    expect(n, 1);
    await s.load();
    expect(n, 1);
    await storage.setStringList('hiddenCategories', []);
    await s.load();
    expect(n, 2);
    expect(s.isVisible(_cat('sports')), isTrue);
  });

  test('F7-T4: ids desconhecidos e repetidos são ignorados e não regravados',
      () async {
    final storage = MemorySettingsStorage(
      lists: {'hiddenCategories': ['xpto', 'sports', 'sports', '']},
    );
    final s = SettingsController(storage: storage);
    await s.load();
    expect(s.visibleCategories.length, newsCategories.length - 1);
    await s.setVisible(_cat('world'), false);
    expect((await storage.getStringList('hiddenCategories'))!.toSet(),
        {'sports', 'world'});
  });

  test('F7-T5: falha a gravar não lança e o estado em memória mantém-se',
      () async {
    final s = SettingsController(storage: _FailingWriteStorage());
    await s.setVisible(_cat('politics'), false);
    expect(s.isVisible(_cat('politics')), isFalse);
  });

  test('F7-T6: ficheiros novos sem material.dart, flutter_localizations nem dart:io',
      () {
    for (final f in [
      'lib/services/settings_controller.dart',
      'lib/screens/categories_screen.dart',
      'lib/screens/settings_screen.dart',
    ]) {
      final src = File(f).readAsStringSync();
      expect(src.contains('package:flutter/material.dart'), isFalse, reason: f);
      expect(src.contains('flutter_localizations'), isFalse, reason: f);
      expect(src.contains('dart:io'), isFalse, reason: f);
    }
  });
}
