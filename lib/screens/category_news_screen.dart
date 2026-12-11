import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../models/news_category.dart';
import '../services/news_service.dart';
import '../utils/i18n.dart';
import '../utils/routes.dart';
import '../widgets/article_card.dart';

/// Notícias de uma categoria, com atualizar (puxar ou botão).
class CategoryNewsScreen extends StatefulWidget {
  const CategoryNewsScreen(
      {super.key, required this.news, required this.category});

  final NewsService news;
  final NewsCategory category;

  @override
  State<CategoryNewsScreen> createState() => _CategoryNewsScreenState();
}

class _CategoryNewsScreenState extends State<CategoryNewsScreen> {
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
          await widget.news.forCategory(widget.category, lang: appLanguage);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [
          IconButton(
            tooltip: tr('Atualizar', 'Refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: ArticleFeed(
        loading: _loading,
        error: _error,
        articles: _articles,
        emptyMessage: tr('Sem notícias nesta categoria.',
            'No news in this category.'),
        onRetry: _load,
        onTap: (a) =>
            Navigator.pushNamed(context, Routes.detail, arguments: a),
      ),
    );
  }
}
