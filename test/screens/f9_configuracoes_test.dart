import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/screens/settings_screen.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';

Widget _wrap(SettingsController s, {double textScale = 1}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: Scaffold(body: SettingsScreen(settings: s)),
);

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late MemorySettingsStorage storage;
  late SettingsController settings;

  setUp(() {
    storage = MemorySettingsStorage();
    settings = SettingsController(storage: storage);
  });

  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('portrait 360x800: Sobre abaixo de Idioma, sem colunas', (
    tester,
  ) async {
    _size(tester, 360, 800);
    await tester.pumpWidget(_wrap(settings));
    final idioma = tester.getTopLeft(find.text('Idioma'));
    final sobre = tester.getTopLeft(find.text('Sobre'));
    expect(sobre.dy, greaterThan(idioma.dy));
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('landscape 800x360: Sobre à direita de Idioma', (tester) async {
    _size(tester, 800, 360);
    await tester.pumpWidget(_wrap(settings));
    final idioma = tester.getTopLeft(find.text('Idioma'));
    final sobre = tester.getTopLeft(find.text('Sobre'));
    expect(sobre.dx, greaterThan(idioma.dx));
    expect((sobre.dy - idioma.dy).abs(), lessThan(2));
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.byType(ListView), findsNWidgets(2));
  });

  testWidgets('landscape: English muda os títulos e grava', (tester) async {
    _size(tester, 800, 360);
    await tester.pumpWidget(_wrap(settings));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Idioma'), findsNothing);
    expect(await storage.getString('language'), 'en');
  });

  for (final (w, h, scale) in [
    (800.0, 360.0, 2.0),
    (1280.0, 800.0, 1.0),
  ]) {
    testWidgets('sem exceções em ${w.toInt()}x${h.toInt()} letra x$scale', (
      tester,
    ) async {
      _size(tester, w, h);
      await tester.pumpWidget(_wrap(settings, textScale: scale));
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('U-Fetch'),
        50,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('U-Fetch'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
