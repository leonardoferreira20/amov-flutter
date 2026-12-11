import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';

Future<List<Uri>> _tapOpen(WidgetTester t, String url) async {
  appLanguage = AppLanguage.pt;
  t.view.physicalSize = const Size(400, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final calls = <Uri>[];
  await t.pumpWidget(MaterialApp(
    home: DetailScreen(
      article: Article(
        id: '1',
        title: 'T',
        description: 'D',
        content: 'C',
        url: url,
        publishedAt: DateTime.utc(2026, 12, 1),
        sourceName: 'F',
      ),
      favorites: FavoritesController(),
      launcher: (u) async {
        calls.add(u);
        return true;
      },
    ),
  ));
  await t.tap(find.text('Abrir notícia original'));
  await t.pump();
  return calls;
}

void main() {
  for (final url in [
    'tel:112',
    'intent://x#Intent;end',
    'file:///etc/hosts',
    'javascript:alert(1)',
    'mailto:a@b.pt',
    '',
    'sem-esquema.pt/a',
  ]) {
    testWidgets('esquema nao permitido "$url" nao abre e mostra SnackBar',
        (t) async {
      final calls = await _tapOpen(t, url);
      expect(calls, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  }

  for (final url in ['HTTP://exemplo.pt/a', 'https://exemplo.pt/a?b=1#c']) {
    testWidgets('url "$url" chama o lancador', (t) async {
      final calls = await _tapOpen(t, url);
      expect(calls, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
    });
  }
}
