import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../models/news_category.dart';
import '../services/news_service.dart';
import '../utils/i18n.dart';
import '../utils/routes.dart';
import '../widgets/article_card.dart';

/// Notícias de uma categoria, com atualizar (puxar ou botão).
class CategoryNewsScreen extends StatefulWidget {
  const CategoryNewsScreen({
    super.key,
    required this.news,
    required this.category,
  });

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
    List<Article>? list;
    String? error;
    try {
      list = await widget.news.forCategory(widget.category, lang: appLanguage);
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
      // Sem tapar os botões do Android (barra do sistema por baixo).
      body: SafeArea(
        top: false,
        child: ArticleFeed(
          loading: _loading,
          error: _error,
          articles: _articles,
          emptyMessage: tr(
            'Sem notícias nesta categoria.',
            'No news in this category.',
          ),
          onRetry: _load,
          onTap: (a) =>
              Navigator.pushNamed(context, Routes.detail, arguments: a),
        ),
      ),
    );
  }
}
