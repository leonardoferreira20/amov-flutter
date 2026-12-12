import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/categories_screen.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/screens/settings_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/settings_controller.dart';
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
      final size = e.value;
      final landscape = size.width > size.height;
      final name =
          '${e.key} ${size.width.toInt()}x${size.height.toInt()} letra ${scale}x';
      final shape = landscape ? find.byType(GridView) : find.byType(ListView);

      testWidgets('Favoritos com 10, $name', (t) async {
        setView(t, size.width, size.height, scale: scale);
        final favs = FavoritesController(
          repository: MemoryFavoritesRepository([
            for (var i = 1; i <= 10; i++) art(i),
          ]),
        );
        await t.pumpWidget(app(FavoritesScreen(favorites: favs)));
        await t.pumpAndSettle();
        expect(find.text('Titulo 1'), findsOneWidget);
        expect(find.byTooltip('Remover dos favoritos'), findsWidgets);
        expect(shape, findsOneWidget);
        await t.scrollUntilVisible(find.text('Titulo 10'), 200);
        expect(find.text('Titulo 10'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('Favoritos vazio, $name', (t) async {
        setView(t, size.width, size.height, scale: scale);
        final favs = FavoritesController(repository: MemoryFavoritesRepository());
        await t.pumpWidget(app(FavoritesScreen(favorites: favs)));
        await t.pumpAndSettle();
        expect(find.textContaining('Ainda não tens favoritos.'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('Categorias, $name', (t) async {
        setView(t, size.width, size.height, scale: scale);
        await t.pumpWidget(
          app(CategoriesScreen(settings: SettingsController())),
        );
        await t.pumpAndSettle();
        expect(find.text('Mostrar/ocultar'), findsOneWidget);
        expect(shape, findsOneWidget);
        final last = find.text(newsCategories.last.name);
        await t.scrollUntilVisible(last, 200);
        expect(last, findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('Categorias, painel, $name', (t) async {
        setView(t, size.width, size.height, scale: scale);
        await t.pumpWidget(
          app(CategoriesScreen(settings: SettingsController())),
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Mostrar/ocultar'));
        await t.pumpAndSettle();
        expect(find.text('Categorias visíveis'), findsOneWidget);
        final panel = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        );
        final last = find.widgetWithText(
          SwitchListTile,
          newsCategories.last.name,
        );
        await t.scrollUntilVisible(last, 100, scrollable: panel.first);
        expect(last, findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('Configurações, $name', (t) async {
        setView(t, size.width, size.height, scale: scale);
        await t.pumpWidget(
          app(SettingsScreen(settings: SettingsController())),
        );
        await t.pumpAndSettle();
        expect(find.text('Idioma'), findsOneWidget);
        await t.scrollUntilVisible(
          find.text('Sobre'),
          100,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Sobre'), findsOneWidget);
        expect(
          find.byType(VerticalDivider),
          landscape ? findsOneWidget : findsNothing,
        );
        await t.scrollUntilVisible(
          find.text('English'),
          -100,
          scrollable: find.byType(Scrollable).first,
        );
        await t.tap(find.text('English'));
        await t.pumpAndSettle();
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Idioma'), findsNothing);
        expect(t.takeException(), isNull);
      });
    }
  }
}
