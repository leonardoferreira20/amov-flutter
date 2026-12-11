import 'package:material_ui/material_ui.dart'; // ChangeNotifier

import '../models/news_category.dart';
import '../utils/i18n.dart';

/// Idioma e categorias visíveis (estado partilhado, D22). F2: só em memória;
/// a F7 guarda em shared_preferences (D3) sem mudar estas assinaturas.
class SettingsController extends ChangeNotifier {
  /// Começa sempre em PT (D24) e põe o `appLanguage` do i18n em PT.
  SettingsController() {
    appLanguage = AppLanguage.pt;
  }

  // Ids ocultos: uma categoria nova aparece visível por omissão.
  final Set<String> _hidden = {};

  // Fonte única: o `appLanguage` global (D22).
  AppLanguage get language => appLanguage;

  /// Muda o idioma, atualiza `appLanguage` e notifica; igual ao atual → nada.
  Future<void> setLanguage(AppLanguage lang) async {
    if (lang == appLanguage) return;
    appLanguage = lang;
    notifyListeners();
  }

  bool isVisible(NewsCategory category) => !_hidden.contains(category.id);

  /// `newsCategories` visíveis, pela ordem da lista.
  List<NewsCategory> get visibleCategories =>
      newsCategories.where(isVisible).toList();

  /// Mostra/oculta e notifica; sem mudança → não notifica.
  Future<void> setVisible(NewsCategory category, bool visible) async {
    final changed = visible
        ? _hidden.remove(category.id)
        : _hidden.add(category.id);
    if (changed) notifyListeners();
  }

  /// Lê o que estiver guardado. F2: não há nada guardado; a F7 implementa.
  Future<void> load() async {}
}
