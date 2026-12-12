import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../services/favorites_repository.dart';
import '../utils/i18n.dart';
import '../utils/routes.dart';

/// Lista de favoritos (sem Scaffold: o _MainShell tem o único Scaffold).
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.favorites});

  final FavoritesController favorites;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _loading = true;
  // Só o estado: o texto é traduzido no build (o idioma pode mudar depois).
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var failed = false;
    try {
      await widget.favorites.load();
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _failed = failed;
      _loading = false;
    });
    // Com a lista já visível, o erro é só um aviso; o ecrã de erro é para a lista vazia.
    if (failed && widget.favorites.favorites.isNotEmpty) {
      // Só aqui (já montado): no initState não se pode usar o contexto.
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
          'Não foi possível carregar os favoritos. Verifica a ligação e tenta de novo.',
          'Could not load favorites. Check your connection and try again.',
        )),
      ));
    }
  }

  Future<void> _remove(Article article) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.favorites.remove(article.id);
    } catch (_) {
      messenger.showSnackBar(SnackBar(
        content: Text(tr(
          'Não foi possível remover o favorito.',
          'Could not remove the favorite.',
        )),
      ));
      return;
    }
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(tr('Removido dos favoritos.', 'Removed from favorites.')),
      action: SnackBarAction(
        label: tr('Anular', 'Undo'),
        onPressed: () async {
          try {
            await widget.favorites.toggle(article);
          } catch (_) {
            messenger.showSnackBar(SnackBar(
              content: Text(tr(
                'Não foi possível anular.',
                'Could not undo.',
              )),
            ));
          }
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.favorites,
      builder: (context, _) {
        final items = widget.favorites.favorites;
        if (_loading && items.isEmpty) {
          return Center(
            child: CircularProgressIndicator(
              semanticsLabel: tr('A carregar', 'Loading'),
            ),
          );
        }
        return OrientationBuilder(
          builder: (context, orientation) => RefreshIndicator(
            onRefresh: _load,
            child: _body(context, items, orientation),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, List<Article> items, Orientation o) {
    const physics = AlwaysScrollableScrollPhysics();
    // Erro/vazio só quando não há nada para mostrar.
    if (items.isEmpty) {
      final isError = _failed;
      return CustomScrollView(
        physics: physics,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isError
                            ? tr(
                                'Não foi possível carregar os favoritos. Verifica a ligação e tenta de novo.',
                                'Could not load favorites. Check your connection and try again.',
                              )
                            : tr(
                                'Ainda não tens favoritos.\nToca no coração de uma notícia para a guardares aqui.',
                                'You have no favorites yet.\nTap the heart on a news article to save it here.',
                              ),
                        textAlign: TextAlign.center,
                      ),
                      if (isError) ...[
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _load,
                          child: Text(tr('Tentar de novo', 'Try again')),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (o == Orientation.portrait) {
      return ListView.builder(
        physics: physics,
        padding: const EdgeInsets.all(8),
        itemCount: items.length,
        itemBuilder: (_, i) => _FavoriteCard(
          article: items[i],
          onRemove: () => _remove(items[i]),
        ),
      );
    }
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return GridView.builder(
      physics: physics,
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 450,
        mainAxisExtent: 110 * scale,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _FavoriteCard(
        article: items[i],
        onRemove: () => _remove(items[i]),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.article, required this.onRemove});

  final Article article;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = _formatDate(article.publishedAt);
    final subtitle =
        article.sourceName.isEmpty ? date : '${article.sourceName} · $date';
    void open() =>
        Navigator.pushNamed(context, Routes.detail, arguments: article);
    // Rótulo como no ArticleCard: "título. fonte, data" (sem fonte: "título. data").
    final label = article.sourceName.isEmpty
        ? '${article.title}. $date'
        : '${article.title}. ${article.sourceName}, $date';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        // O nó do botão cobre a área toda do InkWell; o Remover fica como filho.
        excludeFromSemantics: true,
        child: Semantics(
          container: true,
          button: true,
          label: label,
          onTap: open,
          child: Padding(
            padding:
                const EdgeInsets.only(left: 16, top: 8, bottom: 8, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: tr('Remover dos favoritos', 'Remove from favorites'),
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Data local no formato dd/MM/yyyy HH:mm.
String _formatDate(DateTime d) {
  final l = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}:${two(l.minute)}';
}
