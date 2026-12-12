import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/routes.dart';

Article _art(String id) => Article(
      id: id,
      title: 'Título $id',
      description: 'd',
      content: 'c',
      url: 'https://exemplo.pt/$id',
      publishedAt: DateTime.utc(2026, 1, 1),
      sourceName: 'Fonte',
    );

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  Object? detailArgs;

  Future<FavoritesController> pump(WidgetTester tester) async {
    detailArgs = null;
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('a'), _art('b')]));
    await tester.pumpWidget(MaterialApp(
      routes: {
        Routes.detail: (ctx) {
          detailArgs = ModalRoute.of(ctx)!.settings.arguments;
          return const Scaffold(body: Text('DETALHE'));
        },
      },
      home: Scaffold(body: FavoritesScreen(favorites: c)),
    ));
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('portrait: tocar no favorito abre o detalhe com o Article',
      (tester) async {
    _size(tester, 400, 800);
    await pump(tester);
    expect(find.byType(ListView), findsOneWidget);
    await tester.tap(find.text('Título a'));
    await tester.pumpAndSettle();
    expect(find.text('DETALHE'), findsOneWidget);
    expect((detailArgs as Article).id, 'a');
  });

  testWidgets('landscape: tocar no favorito da grelha abre o detalhe',
      (tester) async {
    _size(tester, 900, 400);
    await pump(tester);
    expect(find.byType(GridView), findsOneWidget);
    await tester.tap(find.text('Título b'));
    await tester.pumpAndSettle();
    expect(find.text('DETALHE'), findsOneWidget);
    expect((detailArgs as Article).id, 'b');
  });

  testWidgets('remover não abre o detalhe e remove', (tester) async {
    _size(tester, 400, 800);
    await pump(tester);
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('DETALHE'), findsNothing);
    expect(detailArgs, isNull);
    expect(find.text('Título a'), findsNothing);
    expect(find.text('Título b'), findsOneWidget);
  });
}
