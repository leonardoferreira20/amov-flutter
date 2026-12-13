import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/main.dart';

void main() {
  testWidgets('MaterialApp tem o título U-Fetch', (tester) async {
    await tester.pumpWidget(const UFetchApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'U-Fetch');
  });

  testWidgets('tema Material 3 com esquema derivado da seed azul do ícone', (
    tester,
  ) async {
    await tester.pumpWidget(const UFetchApp());
    final ctx = tester.element(find.byType(Scaffold));
    final theme = Theme.of(ctx);
    expect(theme.useMaterial3, isTrue);
    final expected = ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0));
    expect(theme.colorScheme.primary, expected.primary);
  });

  testWidgets('ecrã vazio: título na AppBar, sem FAB, lista nem loading', (
    tester,
  ) async {
    await tester.pumpWidget(const UFetchApp());
    await tester.pumpAndSettle(); // F8: a Home real carrega antes de verificar
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('U-Fetch')),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(ListView), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'arranca sem exceções em telemóvel e tablet, portrait e landscape',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 2.0;
      for (final size in const [
        Size(1080, 2400), // telemóvel portrait
        Size(2400, 1080), // telemóvel landscape
        Size(1600, 2560), // tablet portrait
        Size(2560, 1600), // tablet landscape
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(const UFetchApp());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('U-Fetch'),
          ),
          findsOneWidget,
          reason: '$size',
        );
      }
    },
  );
}
