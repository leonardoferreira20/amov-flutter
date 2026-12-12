import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/categories_screen.dart';
import 'package:u_fetch/screens/settings_screen.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

Widget _wrap(Widget body, {double textScale = 1}) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(body: body),
    );

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('F7-T7: painel aberto traduz-se ao mudar o idioma',
      (tester) async {
    _size(tester, 400, 800);
    final s = SettingsController();
    await tester.pumpWidget(_wrap(CategoriesScreen(settings: s)));
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.text('Categorias visíveis'), findsOneWidget);
    expect(find.text('Geral'), findsWidgets);
    await s.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();
    expect(find.text('Visible categories'), findsOneWidget);
    expect(find.text('Categorias visíveis'), findsNothing);
    expect(find.text('General'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F7-T8: landscape baixo com texto 2x: grelha e painel sem overflow',
      (tester) async {
    _size(tester, 800, 320);
    final s = SettingsController();
    await tester.pumpWidget(_wrap(CategoriesScreen(settings: s), textScale: 2));
    expect(find.byType(GridView), findsOneWidget);
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    final last = newsCategories.last;
    await tester.scrollUntilVisible(
      find.widgetWithText(SwitchListTile, last.name),
      100,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(find.widgetWithText(SwitchListTile, last.name));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, last.name));
    await tester.pumpAndSettle();
    expect(s.isVisible(last), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F7-T9: tablet landscape: grelha com várias colunas',
      (tester) async {
    _size(tester, 1280, 800);
    await tester.pumpWidget(
        _wrap(CategoriesScreen(settings: SettingsController())));
    final grid = tester.widget<GridView>(find.byType(GridView));
    final d = grid.gridDelegate
        as SliverGridDelegateWithMaxCrossAxisExtent;
    expect(d.maxCrossAxisExtent, lessThanOrEqualTo(300));
    final a = tester.getTopLeft(find.text('Geral')).dx;
    final b = tester.getTopLeft(find.text('Mundo')).dx;
    expect(a, isNot(b));
    expect(tester.takeException(), isNull);
  });

  testWidgets('F7-T10: Configurações: títulos são header e rótulos EN',
      (tester) async {
    _size(tester, 400, 800);
    final handle = tester.ensureSemantics();
    final s = SettingsController();
    await tester.pumpWidget(_wrap(SettingsScreen(settings: s)));
    expect(
      tester.getSemantics(find.text('Idioma')),
      matchesSemantics(label: 'Idioma', isHeader: true),
    );
    await s.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('About')),
      matchesSemantics(label: 'About', isHeader: true),
    );
    expect(find.text('Português'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    handle.dispose();
  });
}
