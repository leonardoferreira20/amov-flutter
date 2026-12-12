import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/screens/home_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

import 'f9_helpers.dart';

class FailingRepository implements FavoritesRepository {
  @override
  Future<List<Article>> load() async => [];
  @override
  Future<void> save(Article article) async => throw Exception('falhou');
  @override
  Future<void> delete(String id) async => throw Exception('falhou');
}

/// 1.º pedido responde com [first]; os seguintes lançam [error].
FakeNews failsAfterFirst(List<Article> first, Object error) =>
    FakeNews((c) async => c == 1 ? first : throw error);

const generic = 'Ocorreu um erro inesperado.';

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  group('C1 exceção inesperada', () {
    testWidgets('Home mostra mensagem genérica, não fica a carregar',
        (t) async {
      await t.pumpWidget(
          app(HomeScreen(news: FakeNews((_) async => throw StateError('x')))));
      await t.pumpAndSettle();
      expect(find.text(generic), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('Categoria mostra mensagem genérica', (t) async {
      await t.pumpWidget(MaterialApp(
          home: CategoryNewsScreen(
              news: FakeNews((_) async => throw const FormatException('x')),
              category: newsCategories.first)));
      await t.pumpAndSettle();
      expect(find.text(generic), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('Pesquisa mostra mensagem genérica (EN)', (t) async {
      appLanguage = AppLanguage.en;
      await t.pumpWidget(MaterialApp(
          home: SearchScreen(
              news: FakeNews((_) async => throw StateError('x')))));
      await submit(t, 'a');
      await t.pumpAndSettle();
      expect(find.text('An unexpected error occurred.'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('C2 atualizar mantém a lista', () {
    testWidgets('Categoria: durante a atualização a lista fica visível',
        (t) async {
      final second = Completer<List<Article>>();
      final news = FakeNews((c) => c == 1 ? Future.value([art(1)]) : second.future);
      await t.pumpWidget(MaterialApp(
          home: CategoryNewsScreen(
              news: news, category: newsCategories.first)));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Atualizar'));
      await t.pump();
      expect(find.text('Titulo 1'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      second.complete([art(2)]);
      await t.pumpAndSettle();
      expect(find.text('Titulo 2'), findsOneWidget);
    });

    testWidgets('Categoria: falha ao atualizar mantém a lista e mostra SnackBar',
        (t) async {
      final news = failsAfterFirst([art(1)], const NewsException('Sem rede'));
      await t.pumpWidget(MaterialApp(
          home: CategoryNewsScreen(
              news: news, category: newsCategories.first)));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Atualizar'));
      await t.pumpAndSettle();
      expect(find.text('Titulo 1'), findsOneWidget);
      expect(find.widgetWithText(SnackBar, 'Sem rede'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
    });

    testWidgets('Home: puxar e falhar mantém a lista e mostra SnackBar',
        (t) async {
      final news = failsAfterFirst([art(1)], StateError('x'));
      await t.pumpWidget(app(HomeScreen(news: news)));
      await t.pumpAndSettle();
      await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
      await t.pumpAndSettle();
      expect(news.calls, 2);
      expect(find.text('Titulo 1'), findsOneWidget);
      expect(find.widgetWithText(SnackBar, generic), findsOneWidget);
    });

    testWidgets('Pesquisa: puxar e falhar mantém a lista', (t) async {
      final news = failsAfterFirst([art(1)], const NewsException('Sem rede'));
      await t.pumpWidget(MaterialApp(home: SearchScreen(news: news)));
      await submit(t, 'a');
      await t.pumpAndSettle();
      await t.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
      await t.pumpAndSettle();
      expect(find.text('Titulo 1'), findsOneWidget);
      expect(find.widgetWithText(SnackBar, 'Sem rede'), findsOneWidget);
    });

    testWidgets('Categoria: 1.º carregamento ainda mostra spinner', (t) async {
      await t.pumpWidget(MaterialApp(
          home: CategoryNewsScreen(
              news: FakeNews((_) => Completer<List<Article>>().future),
              category: newsCategories.first)));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('C3 Recentes por data', () {
    testWidgets('ordenado por publishedAt decrescente; destaques intactos',
        (t) async {
      setView(t, 400, 3000);
      final list = [
        art(1, at: DateTime.utc(2026, 12, 1)),
        art(2, at: DateTime.utc(2026, 12, 2)),
        art(3, at: DateTime.utc(2026, 12, 3)),
        art(4, at: DateTime.utc(2026, 12, 5)),
        art(5, at: DateTime.utc(2026, 12, 9)),
        art(6, at: DateTime.utc(2026, 12, 7)),
      ];
      await t.pumpWidget(app(HomeScreen(news: fixed(list))));
      await t.pumpAndSettle();
      double y(int i) => t.getTopLeft(find.text('Titulo $i')).dy;
      expect(y(1) < y(2) && y(2) < y(3), isTrue); // destaques: ordem da GNews
      expect(y(5) < y(6) && y(6) < y(4), isTrue); // recentes: mais novo primeiro
      expect(y(3) < y(5), isTrue);
    });
  });

  group('C4 detalhe', () {
    Future<void> pumpDetail(WidgetTester t, Article a,
        {FavoritesController? fav, UrlLauncher? launcher}) async {
      await t.pumpWidget(MaterialApp(
          home: DetailScreen(
        article: a,
        favorites: fav ?? FavoritesController(),
        launcher: launcher ?? (_) async => true,
      )));
    }

    testWidgets('toques enquanto abre não abrem duas vezes', (t) async {
      final done = Completer<bool>();
      var opened = 0;
      await pumpDetail(t, art(1), launcher: (_) {
        opened++;
        return done.future;
      });
      await t.tap(find.text('Abrir notícia original'));
      await t.pump();
      await t.tap(find.text('Abrir notícia original'));
      await t.pump();
      expect(opened, 1);
      done.complete(true);
      await t.pump();
      await t.tap(find.text('Abrir notícia original'));
      await t.pump();
      expect(opened, 2); // depois de abrir, volta a funcionar
    });

    testWidgets('falha do favorito mostra SnackBar', (t) async {
      final fav = FavoritesController(repository: FailingRepository());
      await pumpDetail(t, art(1), fav: fav);
      await t.tap(find.byTooltip('Adicionar aos favoritos'));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('remove o marcador de corte do conteúdo', (t) async {
      for (final (raw, shown) in [
        ('Texto cortado… [2563 chars]', 'Texto cortado'),
        ('Texto cortado [2563 chars]', 'Texto cortado'),
        ('Texto com [12 chars] no meio e mais', 'Texto com [12 chars] no meio e mais'),
      ]) {
        await pumpDetail(t, art(1, content: raw));
        await t.pump();
        expect(find.text(shown), findsOneWidget, reason: raw);
      }
    });

    testWidgets('conteúdo só com o marcador omite a secção', (t) async {
      await pumpDetail(t, art(1, content: '[2563 chars]'));
      expect(find.textContaining('chars'), findsNothing);
      expect(find.text('Resumo 1'), findsOneWidget);
    });
  });
}
