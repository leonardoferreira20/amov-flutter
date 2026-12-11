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
    try {
      final list =
          await widget.news.topHeadlines(lang: appLanguage, max: 10);
      if (!mounted) return;
      setState(() {
        _articles = list;
        _loading = false;
      });
    } on NewsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final featured = _articles.take(3).toList();
    final recent = _articles.skip(3).toList();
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
                Icon(Icons.newspaper,
                    size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text('U-Fetch',
                    style: Theme.of(context).textTheme.headlineMedium),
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
