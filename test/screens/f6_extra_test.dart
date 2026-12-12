import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/utils/routes.dart';

Article _art(String id, {String source = 'Fonte', String? title}) => Article(
      id: id,
      title: title ?? 'Título $id',
      description: 'd',
      content: 'c',
      url: 'https://exemplo.pt/$id',
      publishedAt: DateTime.utc(2026, 1, 1),
      sourceName: source,
    );

/// Falha o load quando [fail] está ligado.
class _FlakyLoadRepo extends MemoryFavoritesRepository {
  _FlakyLoadRepo([super.initial]);
  bool fail = false;
  @override
  Future<List<Article>> load() async {
    if (fail) throw StateError('sem rede');
    return super.load();
  }
}

/// Apaga bem mas falha ao guardar (o "Anular" usa save).
class _FailSaveRepo extends MemoryFavoritesRepository {
  _FailSaveRepo([super.initial]);
  @override
  Future<void> save(Article article) async => throw StateError('falhou');
}

Widget _wrap(FavoritesController c) => MaterialApp(
      home: Scaffold(body: FavoritesScreen(favorites: c)),
      // F8: tocar num favorito abre o detalhe.
      routes: {
        Routes.detail: (_) => const Scaffold(body: Text('DETALHE')),
      },
    );

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('fonte vazia mostra só a data, sem separador', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('a', source: '')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(find.textContaining('·'), findsNothing);
    expect(find.textContaining('01/01/2026'), findsOneWidget);
  });

  testWidgets('tablet landscape 1280x800: grelha com várias colunas',
      (tester) async {
    _size(tester, 1280, 800);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository(
            [for (var i = 0; i < 6; i++) _art('$i')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(GridView), findsOneWidget);
    final xs = {
      for (var i = 0; i < 6; i++)
        tester.getTopLeft(find.text('Título $i')).dx.round()
    };
    expect(xs.length, greaterThan(1));
  });

  testWidgets('título enorme em 320 px fica cortado sem overflow',
      (tester) async {
    _size(tester, 320, 640);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository(
            [_art('a', title: List.filled(80, 'palavra').join(' '))]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final t = tester.widget<Text>(find.textContaining('palavra palavra'));
    expect(t.maxLines, 2);
    expect(t.overflow, TextOverflow.ellipsis);
  });

  testWidgets(
      'refresh falhado mantém a lista; novo refresh com sucesso atualiza',
      (tester) async {
    _size(tester, 400, 800);
    final repo = _FlakyLoadRepo([_art('a')]);
    await tester.pumpWidget(_wrap(FavoritesController(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
    repo.fail = true;
    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    // Recupera: o repositório passa a ter mais um favorito.
    repo.fail = false;
    await repo.save(_art('b'));
    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
    expect(find.text('Título b'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('Anular com falha no repositório mostra SnackBar de erro',
      (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(repository: _FailSaveRepo([_art('a')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Não foi possível anular.'), findsOneWidget);
    expect(find.text('Título a'), findsNothing);
  });

  testWidgets('mudar o idioma traduz a mensagem de erro já mostrada',
      (tester) async {
    _size(tester, 400, 800);
    final repo = _FlakyLoadRepo()..fail = true;
    final c = FavoritesController(repository: repo);
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(find.text('Tentar de novo'), findsOneWidget);
    appLanguage = AppLanguage.en;
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load favorites'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  // F8: antes não navegava; agora abre o detalhe (aprovado pelo Leonardo).
  testWidgets('tocar no cartão abre o detalhe sem lançar', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('a')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Título a'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('DETALHE'), findsOneWidget);
    expect(find.byType(FavoritesScreen), findsNothing);
  });
}
