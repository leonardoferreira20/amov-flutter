import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/routes.dart';

Article _art(String id, {String source = 'Fonte'}) => Article(
  id: id,
  title: 'Título $id',
  description: 'd',
  content: 'c',
  url: 'https://exemplo.pt/$id',
  publishedAt: DateTime(2026, 1, 2, 9, 5),
  sourceName: source,
);

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  Object? detailArgs;

  Future<void> pump(WidgetTester tester, List<Article> items) async {
    detailArgs = null;
    final c = FavoritesController(repository: MemoryFavoritesRepository(items));
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          Routes.detail: (ctx) {
            detailArgs = ModalRoute.of(ctx)!.settings.arguments;
            return const Scaffold(body: Text('DETALHE'));
          },
        },
        home: Scaffold(body: FavoritesScreen(favorites: c)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('cartão é um botão com tap e rótulo "título. fonte, data"', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    _size(tester, 400, 800);
    await pump(tester, [_art('a')]);
    const label = 'Título a. Fonte, 02/01/2026 09:05';
    final node = find.bySemanticsLabel(label);
    expect(node, findsOneWidget);
    expect(
      tester.getSemantics(node),
      isSemantics(isButton: true, label: label, hasTapAction: true),
    );
    expect(find.bySemanticsLabel(RegExp('Título a')), findsOneWidget);
    h.dispose();
  });

  testWidgets('fonte vazia: "título. data" sem vírgula solta', (tester) async {
    final h = tester.ensureSemantics();
    _size(tester, 400, 800);
    await pump(tester, [_art('a', source: '')]);
    expect(find.bySemanticsLabel('Título a. 02/01/2026 09:05'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'\. ,|, ,')), findsNothing);
    h.dispose();
  });

  testWidgets('remover é um nó à parte, botão com tooltip, e remove', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    _size(tester, 400, 800);
    await pump(tester, [_art('a')]);
    final node = find.byTooltip('Remover dos favoritos');
    expect(node, findsOneWidget);
    final data = tester.getSemantics(node).getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.tooltip, 'Remover dos favoritos');
    expect(data.label, isNot(contains('Título')));
    tester.semantics.tap(
      find.semantics.byPredicate((n) => n.tooltip == 'Remover dos favoritos'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Removido dos favoritos.'), findsOneWidget);
    expect(find.text('Título a'), findsNothing);
    h.dispose();
  });

  testWidgets('acionar o nó do cartão abre o detalhe com o artigo', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    _size(tester, 400, 800);
    await pump(tester, [_art('a')]);
    tester.semantics.tap(find.semantics.byLabel(RegExp('^Título a\\.')));
    await tester.pumpAndSettle();
    expect(find.text('DETALHE'), findsOneWidget);
    expect((detailArgs as Article).id, 'a');
    h.dispose();
  });

  testWidgets('landscape (grelha): mesmo rótulo', (tester) async {
    final h = tester.ensureSemantics();
    _size(tester, 900, 400);
    await pump(tester, [_art('a')]);
    expect(find.byType(GridView), findsOneWidget);
    expect(
      find.bySemanticsLabel('Título a. Fonte, 02/01/2026 09:05'),
      findsOneWidget,
    );
    h.dispose();
  });

  testWidgets('nó do cartão cobre a área do InkWell', (tester) async {
    final h = tester.ensureSemantics();
    _size(tester, 400, 800);
    await pump(tester, [_art('a')]);
    final node = tester.getSemantics(
      find.bySemanticsLabel('Título a. Fonte, 02/01/2026 09:05'),
    );
    final ink = tester.getRect(find.byType(InkWell).first);
    final rect = node.rect;
    expect(rect.width, greaterThanOrEqualTo(ink.width - 1));
    expect(rect.height, greaterThanOrEqualTo(ink.height - 1));
    h.dispose();
  });
}
