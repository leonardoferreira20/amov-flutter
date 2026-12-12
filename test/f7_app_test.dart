import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:u_fetch/main.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  Future<SettingsController> loaded(MemorySettingsStorage storage) async {
    final s = SettingsController(storage: storage);
    await s.load();
    return s;
  }

  testWidgets('idioma guardado aparece logo no 1.º ecrã', (tester) async {
    final s = await loaded(MemorySettingsStorage(strings: {'language': 'en'}));
    await tester.pumpWidget(UFetchApp(settings: s));
    final nav = find.byType(BottomNavigationBar);
    for (final label in ['Home', 'Categories', 'Favorites', 'Settings']) {
      expect(
        find.descendant(of: nav, matching: find.text(label)),
        findsOneWidget,
      );
    }
  });

  testWidgets('categorias ocultas guardadas não aparecem', (tester) async {
    final s = await loaded(
      MemorySettingsStorage(lists: {'hiddenCategories': ['politics']}),
    );
    await tester.pumpWidget(UFetchApp(settings: s));
    await tester.tap(find.byIcon(Icons.category));
    await tester.pump();
    expect(find.text('Política'), findsNothing);
    expect(find.text('Desporto'), findsOneWidget);
  });

  testWidgets('tocar numa categoria abre o ecrã provisório e volta', (
    tester,
  ) async {
    await tester.pumpWidget(UFetchApp(settings: SettingsController()));
    await tester.tap(find.byIcon(Icons.category));
    await tester.pump();
    await tester.tap(find.text('Desporto'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Desporto')),
      findsOneWidget,
    );
    expect(find.byType(BottomNavigationBar), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Desporto'), findsOneWidget);
    expect(find.text('Mostrar/ocultar'), findsOneWidget);
  });

  testWidgets('mudar idioma nas Configurações grava e persiste', (
    tester,
  ) async {
    final storage = MemorySettingsStorage();
    final s = await loaded(storage);
    await tester.pumpWidget(UFetchApp(settings: s));
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Favorites'), findsOneWidget);
    expect(await storage.getString('language'), 'en');

    appLanguage = AppLanguage.pt;
    final reopened = await loaded(storage);
    expect(reopened.language, AppLanguage.en);
  });

  for (final size in [const Size(400, 800), const Size(800, 400)]) {
    testWidgets('4 separadores sem exceções em $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UFetchApp(settings: SettingsController()));
      for (final icon in [
        Icons.category,
        Icons.favorite,
        Icons.settings,
        Icons.home,
      ]) {
        await tester.tap(find.byIcon(icon));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
