import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';

Article _art(String id, {String source = 'Fonte'}) => Article(
      id: id,
      title: 'Título $id',
      description: 'd',
      content: 'c',
      url: 'https://exemplo.pt/$id',
      publishedAt: DateTime.utc(2026, 1, 1),
      sourceName: source,
    );

class _CountingRepo extends MemoryFavoritesRepository {
  int loads = 0;
  @override
  Future<List<Article>> load() {
    loads++;
    return super.load();
  }
}

class _FailLoadRepo extends MemoryFavoritesRepository {
  _FailLoadRepo([super.initial]);
  bool fail = true;
  @override
  Future<List<Article>> load() async {
    if (fail) throw StateError('sem rede');
    return super.load();
  }
}

class _FailDeleteRepo extends MemoryFavoritesRepository {
  _FailDeleteRepo([super.initial]);
  @override
  Future<void> delete(String id) async => throw StateError('falhou');
}

Widget _wrap(FavoritesController c, {double scale = 1}) => MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: FavoritesScreen(favorites: c),
          ),
        ),
      ),
    );

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('com dados: títulos e fonte · data pela ordem', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('b'), _art('a')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(find.text('Título b'), findsOneWidget);
    expect(find.textContaining('Fonte · '), findsNWidgets(2));
    expect(tester.getTopLeft(find.text('Título b')).dy,
        lessThan(tester.getTopLeft(find.text('Título a')).dy));
  });

  testWidgets('vazio mostra a mensagem', (tester) async {
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(FavoritesController()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ainda não tens favoritos.'), findsOneWidget);
  });

  testWidgets('erro no load e Tentar de novo', (tester) async {
    _size(tester, 400, 800);
    final repo = _FailLoadRepo([_art('a')]);
    await tester.pumpWidget(_wrap(FavoritesController(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('remover e anular', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('a')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsNothing);
    expect(find.text('Removido dos favoritos.'), findsOneWidget);
    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
  });

  testWidgets('remover com falha mantém o item', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(repository: _FailDeleteRepo([_art('a')]));
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível remover o favorito.'), findsOneWidget);
    expect(find.text('Título a'), findsOneWidget);
  });

  testWidgets('puxar para atualizar no vazio recarrega', (tester) async {
    _size(tester, 400, 800);
    final repo = _CountingRepo();
    await tester.pumpWidget(_wrap(FavoritesController(repository: repo)));
    await tester.pumpAndSettle();
    expect(repo.loads, 1);
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
  });

  testWidgets('portrait lista, landscape grelha', (tester) async {
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('a')]));
    _size(tester, 400, 800);
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    _size(tester, 800, 400);
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('landscape com texto a 2x sem overflow', (tester) async {
    _size(tester, 800, 400);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([
      for (var i = 0; i < 4; i++)
        _art('$i', source: 'Fonte com nome bastante comprido')
    ]));
    await tester.pumpWidget(_wrap(c, scale: 2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('toggle por fora aparece sem recarregar', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController();
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    await c.toggle(_art('x'));
    await tester.pumpAndSettle();
    expect(find.text('Título x'), findsOneWidget);
  });

  testWidgets('refresh falhado com lista carregada: lista fica e SnackBar avisa',
      (tester) async {
    _size(tester, 400, 800);
    final repo = _FailLoadRepo([_art('a')])..fail = false;
    await tester.pumpWidget(_wrap(FavoritesController(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
    repo.fail = true;
    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('erro com lista vazia mostra o ecrã de erro sem SnackBar',
      (tester) async {
    _size(tester, 400, 800);
    final repo = _FailLoadRepo();
    await tester.pumpWidget(_wrap(FavoritesController(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('erro com lista vazia + toggle por fora mostra o favorito',
      (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(repository: _FailLoadRepo());
    await tester.pumpWidget(_wrap(c));
    await tester.pumpAndSettle();
    expect(find.text('Tentar de novo'), findsOneWidget);
    await c.toggle(_art('x'));
    await tester.pumpAndSettle();
    expect(find.text('Título x'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('em EN os textos aparecem em inglês', (tester) async {
    _size(tester, 400, 800);
    appLanguage = AppLanguage.en;
    await tester.pumpWidget(_wrap(FavoritesController()));
    await tester.pumpAndSettle();
    expect(find.textContaining('You have no favorites yet.'), findsOneWidget);
  });

  testWidgets('separador Favoritos mostra o ecrã', (tester) async {
    _size(tester, 400, 800);
    final c = FavoritesController(
        repository: MemoryFavoritesRepository([_art('a')]));
    await tester.pumpWidget(UFetchApp(favorites: c));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(find.text('Título a'), findsOneWidget);
  });
}
