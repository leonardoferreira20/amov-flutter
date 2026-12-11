import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../services/news_service.dart';
import '../utils/i18n.dart';
import '../utils/routes.dart';
import '../widgets/article_card.dart';

/// Pesquisa por palavra com filtro de idioma. Só pesquisa ao submeter (limite 1 pedido/s).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.news});

  final NewsService news;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  late AppLanguage _lang = appLanguage;
  bool _searched = false;
  bool _loading = false;
  String? _error;
  List<Article> _articles = const [];
  int _ticket = 0; // ignora respostas de pesquisas antigas

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    final ticket = ++_ticket;
    setState(() {
      _searched = true;
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.news.search(q, lang: _lang);
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _articles = list;
        _loading = false;
      });
    } on NewsException catch (e) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Pesquisar', 'Search'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: tr('Palavra a pesquisar', 'Search word'),
                suffixIcon: IconButton(
                  tooltip: tr('Pesquisar', 'Search'),
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                for (final l in AppLanguage.values)
                  ChoiceChip(
                    label: Text(l.code.toUpperCase()),
                    selected: _lang == l,
                    onSelected: (_) {
                      setState(() => _lang = l);
                      if (_searched) _search();
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: !_searched
                ? StatusMessage(
                    message: tr('Escreva uma palavra e pesquise.',
                        'Type a word and search.'))
                : ArticleFeed(
                    loading: _loading,
                    error: _error,
                    articles: _articles,
                    emptyMessage: tr('Sem resultados.', 'No results.'),
                    onRetry: _search,
                    onTap: (a) => Navigator.pushNamed(context, Routes.detail,
                        arguments: a),
                  ),
          ),
        ],
      ),
    );
  }
}
