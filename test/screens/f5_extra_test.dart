import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/detail_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/utils/i18n.dart';

Article art({
  String url = 'https://x.pt/a?b=1&c=2#f',
  String title = 'Titulo T',
  String content = 'Conteudo Y',
  String sourceName = 'Fonte F',
  String? image,
}) =>
    Article(
      id: '1',
      title: title,
      description: 'Resumo X',
      content: content,
      url: url,
      image: image,
      publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: sourceName,
    );

Future<void> pump(
  WidgetTester t,
  Article a,
  FavoritesController fav, {
  UrlLauncher? launcher,
  Size size = const Size(400, 800),
  double scale = 1.0,
  AppLanguage lang = AppLanguage.pt,
}) async {
  appLanguage = lang;
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: DetailScreen(
      article: a,
      favorites: fav,
      launcher: launcher ?? (_) async => true,
    ),
  ));
}

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  testWidgets('url com query e fragmento chega intacto ao lancador', (t) async {
    final calls = <Uri>[];
    await pump(t, art(), FavoritesController(), launcher: (u) async {
      calls.add(u);
      return true;
    });
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(calls.single.toString(), 'https://x.pt/a?b=1&c=2#f');
  });

  testWidgets('url vazio ou sem esquema nao chama o lancador e avisa',
      (t) async {
    for (final bad in ['', 'x.pt/sem-esquema']) {
      var calls = 0;
      await pump(t, art(url: bad), FavoritesController(), launcher: (_) async {
        calls++;
        return true;
      });
      await t.tap(find.text('Abrir notícia original'));
      await t.pump();
      expect(calls, 0, reason: 'url "$bad"');
      expect(find.byType(SnackBar), findsOneWidget, reason: 'url "$bad"');
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('toque duplo no botao chama o lancador duas vezes', (t) async {
    var calls = 0;
    await pump(t, art(), FavoritesController(), launcher: (_) async {
      calls++;
      return true;
    });
    await t.tap(find.text('Abrir notícia original'));
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(calls, 2);
    expect(t.takeException(), isNull);
  });

  testWidgets('favorito ja ativo na entrada e reflete mudanca externa',
      (t) async {
    final fav = FavoritesController();
    await fav.toggle(art());
    await pump(t, art(), fav);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await fav.remove('1'); // mudança vinda de fora do ecrã
    await t.pump();
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('tooltip do favorito segue o idioma PT/EN', (t) async {
    await pump(t, art(), FavoritesController());
    expect(find.byTooltip('Adicionar aos favoritos'), findsOneWidget);
    await pump(t, art(), FavoritesController(), lang: AppLanguage.en);
    expect(find.byTooltip('Add to favorites'), findsOneWidget);
    expect(find.text('Open original article'), findsOneWidget);
    expect(find.text('Source: Fonte F'), findsOneWidget);
  });

  testWidgets('fonte vazia mostra "-" em Fonte e Autor', (t) async {
    await pump(t, art(sourceName: ''), FavoritesController());
    expect(find.text('Fonte: -'), findsOneWidget);
    expect(find.text('Autor: -'), findsOneWidget);
  });

  testWidgets('titulo e conteudo enormes a 320 px e texto 2.0x: sem overflow',
      (t) async {
    await pump(
        t,
        art(
            title: 'Titulo ${'muitolongo' * 40}',
            content: List.filled(200, 'palavra').join(' ')),
        FavoritesController(),
        size: const Size(320, 640),
        scale: 2.0);
    expect(t.takeException(), isNull);
    // o botao so fica acessivel fazendo scroll
    await t.scrollUntilVisible(find.text('Abrir notícia original'), 500,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Abrir notícia original'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('landscape 800x400: scroll chega ao botao e este funciona',
      (t) async {
    Uri? opened;
    await pump(t, art(content: List.filled(300, 'palavra').join(' ')),
        FavoritesController(),
        size: const Size(800, 400),
        scale: 1.5,
        launcher: (u) async {
      opened = u;
      return true;
    });
    await t.scrollUntilVisible(find.text('Abrir notícia original'), 300,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('Abrir notícia original'));
    await t.pump();
    expect(opened, isNotNull);
    expect(t.takeException(), isNull);
  });

  testWidgets('imagem que falha mostra placeholder sem excecao', (t) async {
    await pump(t, art(image: 'https://img.invalid/x.jpg'),
        FavoritesController());
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
