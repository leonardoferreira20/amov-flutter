import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/categories_screen.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/utils/routes.dart';

NewsCategory _cat(String id) => newsCategories.firstWhere((c) => c.id == id);

Widget _wrap(SettingsController s, {Object? Function()? onArgs}) => MaterialApp(
      home: Scaffold(body: CategoriesScreen(settings: s)),
      routes: {
        Routes.categoryNews: (ctx) {
          onArgs?.call();
          return Scaffold(
            body: Text(
                'destino ${(ModalRoute.of(ctx)!.settings.arguments as NewsCategory).id}'),
          );
        },
      },
    );

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openPanel(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.tune));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('portrait: categorias numa lista', (tester) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(SettingsController()));
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    expect(find.text('Geral'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Cultura'), 200);
    expect(find.text('Cultura'), findsOneWidget);
  });

  testWidgets('tocar numa categoria abre a rota com o argumento',
      (tester) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(SettingsController()));
    await tester.tap(find.text('Desporto'));
    await tester.pumpAndSettle();
    expect(find.text('destino ${_cat('sports').id}'), findsOneWidget);
  });

  testWidgets('desligar e ligar Política no painel', (tester) async {
    _size(tester, 400, 800);
    final s = SettingsController();
    await tester.pumpWidget(_wrap(s));
    await tester.scrollUntilVisible(find.text('Política'), 200);
    expect(find.text('Política'), findsOneWidget);
    await _openPanel(tester);
    expect(find.text('Categorias visíveis'), findsOneWidget);
    final tile = find.widgetWithText(SwitchListTile, 'Política');
    await tester.scrollUntilVisible(tile, 100,
        scrollable: find
            .descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable))
            .first);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(s.isVisible(_cat('politics')), isFalse);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    // Fecha o painel e confirma que saiu da lista.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    await tester.scrollUntilVisible(find.text('Cultura'), 200);
    expect(find.text('Política'), findsNothing);
    // Volta a ligar.
    await _openPanel(tester);
    await tester.scrollUntilVisible(tile, 100,
        scrollable: find
            .descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable))
            .first);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(s.isVisible(_cat('politics')), isTrue);
  });

  testWidgets('todas ocultas: mensagem e botão que abre o painel',
      (tester) async {
    _size(tester, 400, 800);
    final s = SettingsController();
    for (final c in newsCategories) {
      await s.setVisible(c, false);
    }
    await tester.pumpWidget(_wrap(s));
    expect(find.text('Todas as categorias estão ocultas.'), findsOneWidget);
    await tester.tap(find.text('Mostrar/ocultar categorias'));
    await tester.pumpAndSettle();
    expect(find.text('Categorias visíveis'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsWidgets);
  });

  testWidgets('landscape: grelha', (tester) async {
    _size(tester, 800, 400);
    await tester.pumpWidget(_wrap(SettingsController()));
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Geral'), findsOneWidget);
  });

  testWidgets('EN: nomes em inglês', (tester) async {
    _size(tester, 400, 800);
    final s = SettingsController();
    await tester.pumpWidget(_wrap(s));
    await s.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Show/hide'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sports'), 100);
    expect(find.text('Sports'), findsOneWidget);
  });

  for (final size in const [
    Size(400, 800),
    Size(800, 400),
    Size(800, 1280),
    Size(1280, 800),
  ]) {
    testWidgets('sem exceções em ${size.width}x${size.height}', (tester) async {
      _size(tester, size.width, size.height);
      await tester.pumpWidget(_wrap(SettingsController()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _openPanel(tester);
      expect(find.text('Categorias visíveis'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
