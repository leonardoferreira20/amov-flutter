import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../services/news_service.dart';
import '../utils/i18n.dart';
import '../utils/routes.dart';
import '../widgets/article_card.dart';

/// Home: nome/imagem da app, destaques e recentes com um só pedido à GNews.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.news});

  final NewsService news;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _error;
  List<Article> _articles = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    List<Article>? list;
    String? error;
    try {
      list = await widget.news.topHeadlines(lang: appLanguage, max: 10);
    } on NewsException catch (e) {
      error = e.message;
    } catch (_) {
      error = tr(
        'Ocorreu um erro inesperado.',
        'An unexpected error occurred.',
      );
    }
    if (!mounted) return;
    // Falha com lista já visível: mantém-na e avisa; senão mostra o erro.
    if (list == null && _articles.isNotEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error!)));
      error = null;
    }
    setState(() {
      if (list != null) _articles = list;
      _error = error;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final featured = _articles.take(3).toList();
    final recent = _articles.skip(3).toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return ArticleFeed(
      loading: _loading,
      error: _error,
      articles: _articles,
      emptyMessage: tr('Sem notícias de momento.', 'No news right now.'),
      onRetry: _load,
      onTap: (a) => Navigator.pushNamed(context, Routes.detail, arguments: a),
      header: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.newspaper,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'U-Fetch',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      sections: [
        (tr('Destaques', 'Top stories'), featured),
        (tr('Recentes', 'Recent'), recent),
      ],
    );
  }
}
