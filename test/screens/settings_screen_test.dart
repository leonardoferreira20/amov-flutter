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

AppLanguage _selected(WidgetTester tester) => tester
    .widget<RadioGroup<AppLanguage>>(find.byType(RadioGroup<AppLanguage>))
    .groupValue!;

void main() {
  late MemorySettingsStorage storage;
  late SettingsController settings;

  setUp(() {
    storage = MemorySettingsStorage();
    settings = SettingsController(storage: storage);
  });

  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('arranca com Português selecionado e textos em PT', (
    tester,
  ) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(settings));
    expect(_selected(tester), AppLanguage.pt);
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Sobre'), findsOneWidget);
    expect(find.text('Português'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('English muda tudo para inglês e grava; Português volta', (
    tester,
  ) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(settings));

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.en);
    expect(_selected(tester), AppLanguage.en);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Idioma'), findsNothing);
    expect(await storage.getString('language'), 'en');

    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.pt);
    expect(_selected(tester), AppLanguage.pt);
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Sobre'), findsOneWidget);
    expect(await storage.getString('language'), 'pt');
  });

  testWidgets('tocar na opção já selecionada não notifica', (tester) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(settings));
    var notified = 0;
    settings.addListener(() => notified++);

    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(notified, 0);
    expect(await storage.getString('language'), isNull);
  });

  testWidgets('secção Sobre com U-Fetch e GNews', (tester) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(settings));
    await tester.scrollUntilVisible(find.textContaining('GNews'), 100);
    expect(find.text('U-Fetch'), findsOneWidget);
    expect(find.textContaining('GNews'), findsOneWidget);
  });

  for (final (w, h) in [
    (400.0, 800.0),
    (800.0, 400.0),
    (800.0, 1280.0),
    (1280.0, 800.0),
  ]) {
    testWidgets('sem exceções em ${w.toInt()}x${h.toInt()}', (tester) async {
      _size(tester, w, h);
      await tester.pumpWidget(_wrap(settings));
      expect(find.text('Idioma'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('texto grande em 400x800 sem exceções', (tester) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(settings, textScale: 2));
    await tester.scrollUntilVisible(find.textContaining('GNews'), 100);
    expect(tester.takeException(), isNull);
  });
}
