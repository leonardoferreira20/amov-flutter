import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/category_news_screen.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/screens/home_screen.dart';
import 'package:u_fetch/screens/search_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';

import 'f9_helpers.dart';

const sizes = {
  'telemóvel portrait': Size(360, 800),
  'telemóvel landscape': Size(800, 360),
  'tablet portrait': Size(800, 1280),
  'tablet landscape': Size(1280, 800),
};

void main() {
  setUp(() => appLanguage = AppLanguage.pt);

  for (final scale in [1.0, 1.5]) {
    for (final e in sizes.entries) {
      final name = '${e.key} ${e.value.width.toInt()}x${e.value.height.toInt()} letra ${scale}x';
      final list = [for (var i = 1; i <= 10; i++) art(i)];

      testWidgets('Home, $name', (t) async {
        setView(t, e.value.width, e.value.height, scale: scale);
        await t.pumpWidget(app(HomeScreen(news: fixed(list))));
        await t.pumpAndSettle();
        expect(find.text('U-Fetch'), findsOneWidget);
        expect(find.text('Destaques'), findsOneWidget);
        await t.scrollUntilVisible(find.text('Recentes'), 300,
            scrollable: find.byType(Scrollable).first);
        expect(find.text('Recentes'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('Categoria, $name', (t) async {
        setView(t, e.value.width, e.value.height, scale: scale);
        final news = fixed(list);
        await t.pumpWidget(MaterialApp(
            home: CategoryNewsScreen(
                news: news, category: newsCategories.first)));
        await t.pumpAndSettle();
        expect(find.byTooltip('Atualizar'), findsOneWidget);
        await t.tap(find.byTooltip('Atualizar'));
        await t.pumpAndSettle();
        expect(news.calls, 2);
        expect(t.takeException(), isNull);
      });

      testWidgets('Pesquisa, $name', (t) async {
        setView(t, e.value.width, e.value.height, scale: scale);
        await t.pumpWidget(MaterialApp(home: SearchScreen(news: fixed(list))));
        await t.pumpAndSettle();
        expect(find.byType(TextField), findsOneWidget);
        expect(find.text('PT'), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);
        await submit(t, 'sol');
        await t.pumpAndSettle();
        expect(find.byType(TextField), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('Detalhe, $name', (t) async {
        setView(t, e.value.width, e.value.height, scale: scale);
        await t.pumpWidget(MaterialApp(
            home: DetailScreen(
          article: art(1, content: 'Conteudo ' * 60),
          favorites: FavoritesController(),
          launcher: (_) async => true,
        )));
        await t.pumpAndSettle();
        expect(find.byTooltip('Adicionar aos favoritos'), findsOneWidget);
        await t.scrollUntilVisible(find.text('Abrir notícia original'), 200);
        expect(find.text('Abrir notícia original'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
}
