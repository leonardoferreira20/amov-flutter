import 'package:material_ui/material_ui.dart'; // ChangeNotifier
import 'package:shared_preferences/shared_preferences.dart';

import '../models/news_category.dart';
import '../utils/i18n.dart';

/// Armazenamento chave-valor das definições (injetável, como nos favoritos).
abstract class SettingsStorage {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<List<String>?> getStringList(String key);
  Future<void> setStringList(String key, List<String> value);
}

/// Em memória: valor por omissão da app e dos testes.
class MemorySettingsStorage implements SettingsStorage {
  MemorySettingsStorage({
    Map<String, String>? strings,
    Map<String, List<String>>? lists,
  }) : _strings = {...?strings},
       _lists = {...?lists};

  final Map<String, String> _strings;
  final Map<String, List<String>> _lists;

  @override
  Future<String?> getString(String key) async => _strings[key];

  @override
  Future<void> setString(String key, String value) async =>
      _strings[key] = value;

  @override
  Future<List<String>?> getStringList(String key) async {
    final list = _lists[key];
    return list == null ? null : [...list];
  }

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      _lists[key] = [...value];
}

/// Sobre shared_preferences (D3); a instância só é pedida quando é precisa.
class SharedPrefsSettingsStorage implements SettingsStorage {
  SharedPrefsSettingsStorage({Future<SharedPreferences> Function()? open})
    : _open = open ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _open;
  Future<SharedPreferences>? _prefs;

  Future<SharedPreferences> get _instance async {
    final f = _prefs ??= _open();
    try {
      return await f;
    } catch (_) {
      // Falhou: a próxima chamada tenta abrir de novo.
      if (identical(_prefs, f)) _prefs = null;
      rethrow;
    }
  }

  @override
  Future<String?> getString(String key) async =>
      (await _instance).getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await (await _instance).setString(key, value);
  }

  @override
  Future<List<String>?> getStringList(String key) async =>
      (await _instance).getStringList(key);

  @override
  Future<void> setStringList(String key, List<String> value) async {
    await (await _instance).setStringList(key, value);
  }
}

/// Idioma e categorias visíveis (estado partilhado, D22), guardados no
/// [SettingsStorage] (D3).
class SettingsController extends ChangeNotifier {
  /// Começa sempre em PT (D24) e põe o `appLanguage` do i18n em PT; o que
  /// estiver guardado só entra com [load].
  SettingsController({SettingsStorage? storage})
    : _storage = storage ?? MemorySettingsStorage() {
    appLanguage = AppLanguage.pt;
  }

  static const _languageKey = 'language';
  static const _hiddenKey = 'hiddenCategories';

  final SettingsStorage _storage;

  // Ids ocultos: uma categoria nova aparece visível por omissão.
  final Set<String> _hidden = {};

  // Fonte única: o `appLanguage` global (D22).
  AppLanguage get language => appLanguage;

  /// Muda o idioma, atualiza `appLanguage`, notifica e grava; igual → nada.
  Future<void> setLanguage(AppLanguage lang) async {
    if (lang == appLanguage) return;
    appLanguage = lang;
    notifyListeners();
    try {
      await _storage.setString(_languageKey, lang.code);
    } catch (e) {
      debugPrint('SettingsController: erro a gravar idioma: $e');
    }
  }

  bool isVisible(NewsCategory category) => !_hidden.contains(category.id);

  /// `newsCategories` visíveis, pela ordem da lista.
  List<NewsCategory> get visibleCategories =>
      newsCategories.where(isVisible).toList();

  /// Mostra/oculta, notifica e grava; sem mudança → nada.
  Future<void> setVisible(NewsCategory category, bool visible) async {
    final changed = visible
        ? _hidden.remove(category.id)
        : _hidden.add(category.id);
    if (!changed) return;
    notifyListeners();
    try {
      await _storage.setStringList(_hiddenKey, [
        for (final c in newsCategories)
          if (_hidden.contains(c.id)) c.id,
      ]);
    } catch (e) {
      debugPrint('SettingsController: erro a gravar categorias: $e');
    }
  }

  /// Lê o que estiver guardado; cada chave é independente: falha no idioma
  /// → PT, falha na lista → tudo visível; o que se leu bem mantém-se.
  Future<void> load() async {
    var lang = AppLanguage.pt;
    var hidden = <String>{};
    try {
      lang = AppLanguage.fromCode(await _storage.getString(_languageKey));
    } catch (e) {
      debugPrint('SettingsController: erro a ler idioma: $e');
    }
    try {
      final ids = await _storage.getStringList(_hiddenKey) ?? const [];
      final known = newsCategories.map((c) => c.id).toSet();
      hidden = ids.where(known.contains).toSet();
    } catch (e) {
      debugPrint('SettingsController: erro a ler categorias: $e');
    }
    final changed =
        lang != appLanguage ||
        hidden.length != _hidden.length ||
        !_hidden.containsAll(hidden);
    appLanguage = lang;
    _hidden
      ..clear()
      ..addAll(hidden);
    if (changed) notifyListeners();
  }
}
