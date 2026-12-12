import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/categories_screen.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/screens/settings_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/settings_controller.dart';
import 'package:u_fetch/utils/i18n.dart';
import 'package:u_fetch/utils/routes.dart';

import 'f9_helpers.dart';

/// Repositório cuja 1.ª leitura falha (sem rede); as seguintes funcionam.
class _FlakyRepo extends MemoryFavoritesRepository {
  _FlakyRepo(super.initial);
  int loads = 0;

  @override
  Future<List<Article>> load() async {
    if (++loads == 1) throw Exception('sem rede');
    return super.load();
  }
}

Widget _favApp(FavoritesController c) => MaterialApp(
  routes: {Routes.detail: (_) => const Scaffold(body: Text('DETALHE'))},
  home: Scaffold(body: FavoritesScreen(favorites: c)),
);

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('F9c-T1 Configurações: rodar mantém o idioma e muda o layout', (
    tester,
  ) async {
    final s = SettingsController(storage: MemorySettingsStorage());
    setView(tester, 400, 800);
    await tester.pumpWidget(app(SettingsScreen(settings: s)));
    await s.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();
    expect(find.byType(VerticalDivider), findsNothing);
    setView(tester, 900, 400);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(s.language, AppLanguage.en);
    setView(tester, 400, 800);
    await tester.pumpAndSettle();
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.text('About'), findsOneWidget);
  });

  testWidgets('F9c-T2 Configurações landscape 2x: sem overflow, Sobre alcançável', (
    tester,
  ) async {
    final s = SettingsController(storage: MemorySettingsStorage());
    setView(tester, 640, 360, scale: 2);
    await tester.pumpWidget(app(SettingsScreen(settings: s)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Sobre'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('GNews'), findsOneWidget);
  });

  testWidgets('F9c-T3 Configurações landscape: escolher English traduz tudo', (
    tester,
  ) async {
    final s = SettingsController(storage: MemorySettingsStorage());
    setView(tester, 1280, 800);
    await tester.pumpWidget(app(SettingsScreen(settings: s)));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(s.language, AppLanguage.en);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Sobre'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F9c-T4 Categorias tablet landscape: painel esconde cartão', (
    tester,
  ) async {
    final s = SettingsController(storage: MemorySettingsStorage());
    setView(tester, 1280, 800);
    await tester.pumpWidget(app(CategoriesScreen(settings: s)));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Política'), findsOneWidget);
    await tester.tap(find.text('Mostrar/ocultar'));
    await tester.pumpAndSettle();
    expect(find.text('Categorias visíveis'), findsOneWidget);
    await tester.tap(find.widgetWithText(SwitchListTile, 'Política'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // o painel também tem "Política"; fechar e confirmar na grelha
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Categorias visíveis'), findsNothing);
    expect(find.text('Política'), findsNothing);
  });

  testWidgets('F9c-T5 Categorias: rodar para landscape dá nós de botão', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final s = SettingsController(storage: MemorySettingsStorage());
    setView(tester, 400, 800);
    await tester.pumpWidget(app(CategoriesScreen(settings: s)));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsWidgets);
    setView(tester, 900, 400);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(GridView), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Política'))
          .getSemanticsData().flagsCollection.isButton,
      isTrue,
    );
    h.dispose();
  });

  testWidgets('F9c-T6 Favoritos: rodar mantém itens e remover continua a funcionar', (
    tester,
  ) async {
    final c = FavoritesController(
      repository: MemoryFavoritesRepository([art(1), art(2)]),
    );
    setView(tester, 400, 800);
    await tester.pumpWidget(_favApp(c));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsOneWidget);
    setView(tester, 900, 400);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(find.text('Titulo 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Remover dos favoritos').first);
    await tester.pumpAndSettle();
    expect(find.text('Titulo 1'), findsNothing);
    expect(find.text('Titulo 2'), findsOneWidget);
    expect(c.favorites.length, 1);
  });

  testWidgets('F9c-T7 Favoritos EN: rótulo do cartão e tooltip em inglês', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    appLanguage = AppLanguage.en;
    final c = FavoritesController(
      repository: MemoryFavoritesRepository([art(1)]),
    );
    setView(tester, 900, 400);
    await tester.pumpWidget(_favApp(c));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    expect(find.byTooltip('Remover dos favoritos'), findsNothing);
    final node = find.bySemanticsLabel('Titulo 1. Fonte 1, 01/12/2026 10:30');
    expect(node, findsOneWidget);
    expect(
      tester.getSemantics(node).getSemanticsData().flagsCollection.isButton,
      isTrue,
    );
    h.dispose();
  });

  testWidgets('F9c-T8 Favoritos tablet landscape com erro: puxar recupera', (
    tester,
  ) async {
    final repo = _FlakyRepo([art(1)]);
    final c = FavoritesController(repository: repo);
    setView(tester, 1280, 800);
    await tester.pumpWidget(_favApp(c));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
    expect(find.textContaining('Não foi possível carregar'), findsNothing);
    expect(find.text('Titulo 1'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('F9c-T9 Favoritos vazio em landscape 2x: mensagem, pull e sem overflow', (
    tester,
  ) async {
    final repo = _FlakyRepo([]);
    final c = FavoritesController(repository: repo);
    setView(tester, 640, 360, scale: 2);
    await tester.pumpWidget(_favApp(c));
    await tester.pumpAndSettle();
    // 1.ª leitura falhou: erro com botão; "Tentar de novo" recupera para o vazio
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ainda não tens favoritos'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(repo.loads, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F9c-T10 Favoritos: toque no cartão em landscape abre o detalhe', (
    tester,
  ) async {
    final c = FavoritesController(
      repository: MemoryFavoritesRepository([art(1)]),
    );
    setView(tester, 900, 400);
    await tester.pumpWidget(_favApp(c));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Titulo 1'));
    await tester.pumpAndSettle();
    expect(find.text('DETALHE'), findsOneWidget);
  });
}
