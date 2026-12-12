import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/categories_screen.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/utils/routes.dart';

Widget _wrap(SettingsController s) => MaterialApp(
  home: Scaffold(body: CategoriesScreen(settings: s)),
  routes: {
    Routes.categoryNews: (ctx) => Scaffold(
      body: Text(
        'destino ${(ModalRoute.of(ctx)!.settings.arguments as NewsCategory).id}',
      ),
    ),
  },
);

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('landscape: cartão é um botão com o nome e abre a categoria', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _size(tester, 800, 360);
    await tester.pumpWidget(_wrap(SettingsController()));
    final finder = find.bySemanticsLabel('Política');
    expect(finder, findsOneWidget);
    final node = tester.getSemantics(finder);
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.label, 'Política');
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Política'));
    await tester.pumpAndSettle();
    expect(find.text('destino politics'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('landscape EN: rótulo em inglês', (tester) async {
    final handle = tester.ensureSemantics();
    _size(tester, 800, 360);
    final s = SettingsController();
    await tester.pumpWidget(_wrap(s));
    await s.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();
    final finder = find.bySemanticsLabel('Politics');
    expect(finder, findsOneWidget);
    expect(
      tester.getSemantics(finder).getSemanticsData().flagsCollection.isButton,
      isTrue,
    );
    expect(find.bySemanticsLabel('Política'), findsNothing);
    handle.dispose();
  });

  testWidgets('todas ocultas: mensagem é região viva e botão abre o painel', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _size(tester, 400, 800);
    final s = SettingsController();
    for (final c in newsCategories) {
      await s.setVisible(c, false);
    }
    await tester.pumpWidget(_wrap(s));
    final msg = find.bySemanticsLabel('Todas as categorias estão ocultas.');
    expect(msg, findsOneWidget);
    expect(
      tester.getSemantics(msg).getSemanticsData().flagsCollection.isLiveRegion,
      isTrue,
    );
    await tester.tap(find.text('Mostrar/ocultar categorias'));
    await tester.pumpAndSettle();
    expect(find.text('Categorias visíveis'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('portrait: ListTile exposto como botão com o nome', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _size(tester, 360, 800);
    await tester.pumpWidget(_wrap(SettingsController()));
    final node = tester.getSemantics(find.widgetWithText(ListTile, 'Política'));
    final data = node.getSemanticsData();
    expect(data.label, 'Política');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });
}
