/// Idiomas da app; [code] é o valor do parâmetro `lang` da GNews e o que se
/// guarda nas preferências.
enum AppLanguage {
  pt('pt'),
  en('en');

  const AppLanguage(this.code);

  final String code;

  /// Converte o código guardado; null ou desconhecido → pt (1.º arranque
  /// sempre em PT, D24).
  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.pt;
  }
}

/// Idioma atual dos textos. Começa em PT; quem o muda é o SettingsController.
AppLanguage appLanguage = AppLanguage.pt;

/// Texto no idioma atual.
String tr(String pt, String en) => appLanguage == AppLanguage.en ? en : pt;
