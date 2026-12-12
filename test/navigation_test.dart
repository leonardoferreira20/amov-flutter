import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:u_fetch/main.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  int navIndex(WidgetTester t) => t
      .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
      .currentIndex;
  int stackIndex(WidgetTester t) =>
      t.widget<IndexedStack>(find.byType(IndexedStack)).index!;
  Finder appBarText(String s) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(s));

  testWidgets('arranca no Início com 4 itens', (tester) async {
    await tester.pumpWidget(UFetchApp(news: NewsService(apiKey: '')));
    expect(appBarText('U-Fetch'), findsOneWidget);
    expect(
      tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .items,
      hasLength(4),
    );
    expect(navIndex(tester), 0);
  });

  testWidgets('os 4 separadores navegam', (tester) async {
    await tester.pumpWidget(UFetchApp(news: NewsService(apiKey: '')));
    final steps = {
      Icons.category: ('Categorias', 1),
      Icons.favorite: ('Favoritos', 2),
      Icons.settings: ('Configurações', 3),
    };
    for (final e in steps.entries) {
      await tester.tap(find.byIcon(e.key));
      await tester.pump();
      expect(navIndex(tester), e.value.$2);
      expect(stackIndex(tester), e.value.$2);
      expect(appBarText(e.value.$1), findsOneWidget);
    }
    await tester.tap(find.byIcon(Icons.home));
    await tester.pump();
    expect(navIndex(tester), 0);
    expect(stackIndex(tester), 0);
    expect(appBarText('U-Fetch'), findsOneWidget);
  });

  testWidgets('rótulos mudam com o idioma', (tester) async {
    final settings = SettingsController();
    await tester.pumpWidget(
      UFetchApp(
        news: NewsService(apiKey: ''),
        settings: settings,
      ),
    );
    expect(find.text('Início'), findsWidgets);
    await settings.setLanguage(AppLanguage.en);
    await tester.pump();
    for (final s in ['Home', 'Categories', 'Favorites', 'Settings']) {
      expect(find.text(s), findsWidgets);
    }
    expect(find.text('Início'), findsNothing);
  });

  testWidgets('trocar o controlador de definições mantém a tradução', (
    tester,
  ) async {
    final a = SettingsController();
    final b = SettingsController();
    await tester.pumpWidget(
      UFetchApp(
        news: NewsService(apiKey: ''),
        settings: a,
      ),
    );
    await tester.pumpWidget(
      UFetchApp(
        news: NewsService(apiKey: ''),
        settings: b,
      ),
    );
    await b.setLanguage(AppLanguage.en);
    await tester.pump();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Início'), findsNothing);
  });

  for (final size in const [
    Size(400, 800),
    Size(800, 400),
    Size(800, 1280),
    Size(1280, 800),
  ]) {
    testWidgets('sem exceções em $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UFetchApp(news: NewsService(apiKey: '')));
      for (final i in [Icons.category, Icons.favorite, Icons.settings]) {
        await tester.tap(find.byIcon(i));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
