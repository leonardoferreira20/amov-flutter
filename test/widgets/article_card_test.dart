import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/widgets/article_card.dart';

Article art({String? image}) => Article(
      id: '1',
      title: 'Um título',
      description: '',
      content: '',
      url: 'https://x.pt/1',
      image: image,
      publishedAt: DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: 'Fonte Y',
    );

void main() {
  testWidgets('mostra título, fonte e data; placeholder sem imagem',
      (t) async {
    var taps = 0;
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ArticleCard(article: art(), onTap: () => taps++))));
    expect(find.text('Um título'), findsOneWidget);
    expect(find.textContaining('Fonte Y'), findsOneWidget);
    expect(find.textContaining('/12/2026'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    await t.tap(find.text('Um título'));
    expect(taps, 1);
  });

  testWidgets('imagem que falha mostra placeholder', (t) async {
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ArticleCard(
                article: art(image: 'https://x.pt/a.png'), onTap: () {}))));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });
}
