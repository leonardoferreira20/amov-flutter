import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

/// Armazenamento que falha sempre, para testar o tratamento de erros.
class _ThrowingStorage implements SettingsStorage {
  @override
  Future<String?> getString(String key) async => throw Exception('leitura');

  @override
  Future<void> setString(String key, String value) async =>
      throw Exception('escrita');

  @override
  Future<List<String>?> getStringList(String key) async =>
      throw Exception('leitura');

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      throw Exception('escrita');
}

NewsCategory _cat(String id) => newsCategories.firstWhere((c) => c.id == id);

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  test('nada guardado: PT e todas visíveis', () async {
    final c = SettingsController(storage: MemorySettingsStorage());
    await c.load();
    expect(c.language, AppLanguage.pt);
    expect(c.visibleCategories.length, newsCategories.length);
  });

  test('language en guardado: load dá EN, atualiza tr e notifica', () async {
    final c = SettingsController(
      storage: MemorySettingsStorage(strings: {'language': 'en'}),
    );
    var calls = 0;
    c.addListener(() => calls++);
    await c.load();
    expect(c.language, AppLanguage.en);
    expect(appLanguage, AppLanguage.en);
    expect(tr('olá', 'hello'), 'hello');
    expect(calls, 1);
  });

  test('setLanguage grava e outro controlador recupera', () async {
    final storage = MemorySettingsStorage();
    await SettingsController(storage: storage).setLanguage(AppLanguage.en);
    appLanguage = AppLanguage.pt;
    final other = SettingsController(storage: storage);
    await other.load();
    expect(other.language, AppLanguage.en);
  });

  test('ocultar e voltar a mostrar grava', () async {
    final storage = MemorySettingsStorage();
    final c = SettingsController(storage: storage);
    await c.setVisible(_cat('politics'), false);

    final other = SettingsController(storage: storage);
    await other.load();
    expect(other.isVisible(_cat('politics')), isFalse);
    expect(other.visibleCategories.length, newsCategories.length - 1);

    await c.setVisible(_cat('politics'), true);
    final third = SettingsController(storage: storage);
    await third.load();
    expect(third.isVisible(_cat('politics')), isTrue);
  });

  test('id desconhecido ignorado; idioma desconhecido dá PT', () async {
    final c = SettingsController(
      storage: MemorySettingsStorage(
        strings: {'language': 'xx'},
        lists: {
          'hiddenCategories': ['nope', 'sports'],
        },
      ),
    );
    await c.load();
    expect(c.language, AppLanguage.pt);
    expect(c.isVisible(_cat('sports')), isFalse);
    expect(c.visibleCategories.length, newsCategories.length - 1);
  });

  test('storage que lança: nada rebenta, defaults mantidos', () async {
    final c = SettingsController(storage: _ThrowingStorage());
    await c.load();
    expect(c.language, AppLanguage.pt);
    expect(c.visibleCategories.length, newsCategories.length);

    await c.setLanguage(AppLanguage.en);
    await c.setVisible(_cat('health'), false);
    expect(c.language, AppLanguage.en);
    expect(c.isVisible(_cat('health')), isFalse);
  });

  test('SharedPrefsSettingsStorage faz ida e volta', () async {
    SharedPreferences.setMockInitialValues({});
    final s = SharedPrefsSettingsStorage();
    expect(await s.getString('language'), isNull);
    expect(await s.getStringList('hiddenCategories'), isNull);
    await s.setString('language', 'en');
    await s.setStringList('hiddenCategories', ['a', 'b']);
    expect(await s.getString('language'), 'en');
    expect(await s.getStringList('hiddenCategories'), ['a', 'b']);
  });

  test('idioma lê bem e a lista falha: mantém EN, tudo visível', () async {
    final c = SettingsController(
      storage: _PartialStorage(language: 'en', listFails: true),
    );
    await c.load();
    expect(c.language, AppLanguage.en);
    expect(c.visibleCategories.length, newsCategories.length);
  });

  test('idioma falha e a lista lê bem: PT, Política oculta', () async {
    final c = SettingsController(
      storage: _PartialStorage(
        languageFails: true,
        hidden: const ['politics'],
      ),
    );
    await c.load();
    expect(c.language, AppLanguage.pt);
    expect(c.isVisible(_cat('politics')), isFalse);
    expect(c.visibleCategories.length, newsCategories.length - 1);
  });

  test('abertura falhada dos prefs não fica em cache', () async {
    SharedPreferences.setMockInitialValues({});
    var calls = 0;
    final s = SharedPrefsSettingsStorage(
      open: () async {
        calls++;
        if (calls == 1) throw Exception('abrir');
        return SharedPreferences.getInstance();
      },
    );
    await expectLater(s.getString('language'), throwsException);
    expect(await s.getString('language'), isNull);
    expect(calls, 2);
  });
}

/// Leitura de cada chave pode falhar de forma independente.
class _PartialStorage implements SettingsStorage {
  _PartialStorage({
    this.language,
    this.languageFails = false,
    this.hidden,
    this.listFails = false,
  });

  final String? language;
  final bool languageFails;
  final List<String>? hidden;
  final bool listFails;

  @override
  Future<String?> getString(String key) async =>
      languageFails ? throw Exception('leitura') : language;

  @override
  Future<List<String>?> getStringList(String key) async =>
      listFails ? throw Exception('leitura') : hidden;

  @override
  Future<void> setString(String key, String value) async {}

  @override
  Future<void> setStringList(String key, List<String> value) async {}
}
