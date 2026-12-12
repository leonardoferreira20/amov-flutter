import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/widgets/article_card.dart';

final longTitle = 'Título muito comprido de uma notícia ' * 6;

List<Article> arts() => [
      for (var i = 0; i < 4; i++)
        Article(
          id: '$i',
          title: longTitle,
          description: '',
          content: '',
          url: 'https://x.pt/$i',
          image: null,
          publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
          sourceName: 'Fonte Y',
        ),
    ];

Future<void> pump(WidgetTester t, double width, double scale,
    {bool grid = false}) async {
  t.view.physicalSize = Size(width, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: Scaffold(
      body: CustomScrollView(
        slivers: [ArticleSliver(articles: arts(), onTap: (_) {}, grid: grid)],
      ),
    ),
  ));
}

void main() {
  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('grelha a 1200 px sem overflow com letra ${scale}x', (t) async {
      await pump(t, 1200, scale, grid: true);
      expect(t.takeException(), isNull);
      expect(find.byType(ArticleCard), findsNWidgets(4));
    });
  }

  testWidgets('lista por omissão', (t) async {
    await pump(t, 500, 1.0);
    expect(t.takeException(), isNull);
    expect(find.byType(SliverList), findsOneWidget);
    expect(find.byType(SliverGrid), findsNothing);
  });
}
