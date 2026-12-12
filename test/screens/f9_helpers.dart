import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/services/news_service.dart';
import 'package:u_fetch/utils/i18n.dart';

Article art(int i,
        {DateTime? at, String content = '', String? image, String? title}) =>
    Article(
      id: '$i',
      title: title ?? 'Titulo $i',
      description: 'Resumo $i',
      content: content,
      url: 'https://x.pt/$i',
      image: image,
      publishedAt: at ?? DateTime.utc(2026, 12, 1, 10, 30),
      sourceName: 'Fonte $i',
    );

/// Serviço falso: cada pedido é respondido por [handler] (n.º do pedido).
class FakeNews extends NewsService {
  FakeNews(this.handler) : super(apiKey: 'k');

  Future<List<Article>> Function(int call) handler;
  int calls = 0;

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    required AppLanguage lang,
    int max = 10,
  }) =>
      handler(++calls);

  @override
  Future<List<Article>> forCategory(NewsCategory category,
          {required AppLanguage lang, int max = 10}) =>
      handler(++calls);

  @override
  Future<List<Article>> search(String query,
          {required AppLanguage lang, int max = 10}) =>
      handler(++calls);
}

FakeNews fixed(List<Article> l) => FakeNews((_) async => l);

void setView(WidgetTester t, double w, double h, {double scale = 1}) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(w, h);
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
}

/// Scaffold: as SnackBars e o scroll precisam de um.
Widget app(Widget home) => MaterialApp(home: Scaffold(body: home));

Future<void> submit(WidgetTester t, String q) async {
  await t.enterText(find.byType(TextField), q);
  await t.testTextInput.receiveAction(TextInputAction.search);
}
