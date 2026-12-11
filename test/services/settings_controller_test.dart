import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  NewsCategory cat(String id) => newsCategories.firstWhere((c) => c.id == id);

  test('começa em PT e repõe appLanguage em PT', () {
    appLanguage = AppLanguage.en;
    final c = SettingsController();
    expect(c.language, AppLanguage.pt);
    expect(appLanguage, AppLanguage.pt);
  });

  test('setLanguage(en) muda idioma, tr e notifica 1 vez', () async {
    final c = SettingsController();
    var n = 0;
    c.addListener(() => n++);
    await c.setLanguage(AppLanguage.en);
    expect(c.language, AppLanguage.en);
    expect(tr('a', 'b'), 'b');
    expect(n, 1);
  });

  test('repetir o mesmo idioma não notifica', () async {
    final c = SettingsController();
    var n = 0;
    c.addListener(() => n++);
    await c.setLanguage(AppLanguage.pt);
    expect(n, 0);
  });

  test('todas as categorias visíveis no início', () {
    final c = SettingsController();
    expect(c.visibleCategories.length, newsCategories.length);
    expect(c.isVisible(cat('politics')), isTrue);
  });

  test('ocultar e voltar a mostrar', () async {
    final c = SettingsController();
    var n = 0;
    c.addListener(() => n++);
    await c.setVisible(cat('politics'), false);
    expect(c.isVisible(cat('politics')), isFalse);
    expect(
      c.visibleCategories.map((e) => e.id).toList(),
      newsCategories.map((e) => e.id).where((id) => id != 'politics').toList(),
    );
    expect(n, 1);
    await c.setVisible(cat('politics'), true);
    expect(c.isVisible(cat('politics')), isTrue);
    expect(c.visibleCategories.length, newsCategories.length);
    expect(n, 2);
  });

  test('ocultar o que já está oculto não notifica', () async {
    final c = SettingsController();
    await c.setVisible(cat('politics'), false);
    var n = 0;
    c.addListener(() => n++);
    await c.setVisible(cat('politics'), false);
    expect(n, 0);
  });

  test('idioma global: uma só fonte de verdade entre controladores', () async {
    final a = SettingsController();
    await a.setLanguage(AppLanguage.en);
    final b = SettingsController(); // 1.º arranque repõe PT
    expect(a.language, AppLanguage.pt);
    expect(b.language, AppLanguage.pt);
    var n = 0;
    a.addListener(() => n++);
    await a.setLanguage(AppLanguage.en);
    expect(tr('a', 'b'), 'b');
    expect(n, 1);
  });
}
