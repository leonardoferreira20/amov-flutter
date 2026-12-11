import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';

Article art({String description = 'Resumo X', String content = 'Conteudo Y'}) =>
    Article(
      id: '1',
      title: 'Titulo T',
      description: description,
      content: content,
      url: 'https://x.pt/1',
      publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: 'Fonte F',
    );

Future<void> pump(
  WidgetTester t,
  Article a,
  FavoritesController fav, {
  UrlLauncher? launcher,
  Size size = const Size(400, 800),
}) async {
  appLanguage = AppLanguage.pt;
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    home: DetailScreen(
      article: a,
      favorites: fav,
      launcher: launcher ?? (_) async => true,
    ),
  ));
}

void main() {
  testWidgets('mostra todos os campos', (t) async {
    await pump(t, art(), FavoritesController());
    expect(find.text('Titulo T'), findsOneWidget);
    expect(find.text('Resumo X'), findsOneWidget);
    expect(find.text('Conteudo Y'), findsOneWidget);
    expect(find.text('Fonte: Fonte F'), findsOneWidget);
    expect(find.text('Autor: Fonte F'), findsOneWidget);
    expect(find.textContaining('/2026'), findsOneWidget);
    expect(find.text('Abrir notícia original'), findsOneWidget);
  });

  testWidgets('omite secoes vazias e mostra placeholder sem imagem',
      (t) async {
    await pump(t, art(description: '', content: ''), FavoritesController());
    expect(find.text('Resumo X'), findsNothing);
    expect(find.text('Conteudo Y'), findsNothing);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });

  testWidgets('botao do original chama o lancador com o url', (t) async {
    Uri? opened;
    await pump(t, art(), FavoritesController(), launcher: (u) async {
      opened = u;
      return true;
    });
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(opened, Uri.parse('https://x.pt/1'));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('erro do lancador mostra SnackBar', (t) async {
    await pump(t, art(), FavoritesController(), launcher: (_) async => false);
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('excecao do lancador mostra SnackBar', (t) async {
    await pump(t, art(), FavoritesController(),
        launcher: (_) async => throw Exception('x'));
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('favorito alterna icone e controller', (t) async {
    final fav = FavoritesController();
    await pump(t, art(), fav);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    await t.tap(find.byType(IconButton));
    await t.pump();
    expect(fav.isFavorite('1'), isTrue);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await t.tap(find.byType(IconButton));
    await t.pump();
    expect(fav.isFavorite('1'), isFalse);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('layout largo e estreito sem excecoes', (t) async {
    await pump(t, art(), FavoritesController(), size: const Size(1200, 600));
    expect(find.text('Titulo T'), findsOneWidget);
    expect(t.takeException(), isNull);
    await pump(t, art(), FavoritesController(), size: const Size(320, 600));
    await t.pump();
    expect(find.text('Titulo T'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
