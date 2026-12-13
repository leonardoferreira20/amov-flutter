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
  final _fieldKey = GlobalKey(); // o campo sobrevive à rotação (foco e teclado)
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

  /// [refresh] (puxar para atualizar) mantém a lista visível; uma pesquisa nova limpa-a.
  Future<void> _search({bool refresh = false}) async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    final ticket = ++_ticket;
    setState(() {
      _searched = true;
      _loading = true;
      _error = null;
      if (!refresh) _articles = const [];
    });
    List<Article>? list;
    String? error;
    try {
      list = await widget.news.search(q, lang: _lang);
    } on NewsException catch (e) {
      error = e.message;
    } catch (_) {
      error = tr(
        'Ocorreu um erro inesperado.',
        'An unexpected error occurred.',
      );
    }
    if (!mounted || ticket != _ticket) return;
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

  Widget _controls() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: TextField(
          key: _fieldKey,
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
    ],
  );

  Widget _results() => !_searched
      ? StatusMessage(
          message: tr(
            'Escreva uma palavra e pesquise.',
            'Type a word and search.',
          ),
        )
      : ArticleFeed(
          loading: _loading,
          error: _error,
          articles: _articles,
          emptyMessage: tr('Sem resultados.', 'No results.'),
          onRetry: () => _search(refresh: true),
          onTap: (a) =>
              Navigator.pushNamed(context, Routes.detail, arguments: a),
        );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Pesquisar', 'Search'))),
      // Sem tapar os botões do Android (barra do sistema por baixo).
      body: SafeArea(
        top: false,
        child: OrientationBuilder(
          builder: (context, orientation) =>
              orientation == Orientation.landscape
              ? Row(
                  children: [
                    Expanded(child: SingleChildScrollView(child: _controls())),
                    Expanded(flex: 2, child: _results()),
                  ],
                )
              : Column(
                  children: [
                    _controls(),
                    Expanded(child: _results()),
                  ],
                ),
        ),
      ),
    );
  }
}
