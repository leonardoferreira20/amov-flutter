import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../utils/i18n.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String formatArticleDate(DateTime d) {
  final l = d.toLocal();
  return '${_two(l.day)}/${_two(l.month)}/${l.year} ${_two(l.hour)}:${_two(l.minute)}';
}

/// Cartão de uma notícia: imagem (placeholder se faltar/falhar), título, fonte e data.
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article, required this.onTap});

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined),
    );
    final image = article.image;
    final date = formatArticleDate(article.publishedAt);
    // Um só nó semântico: botão com título, fonte e data.
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${article.title}. ${article.sourceName}, $date',
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.all(8),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: image == null
                    ? placeholder
                    : Image.network(
                        image,
                        fit: BoxFit.cover,
                        semanticLabel: article.title,
                        errorBuilder: (_, _, _) => placeholder,
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${article.sourceName} · $date',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Notícias em lista ou, com [grid] (landscape), em grelha, como sliver.
class ArticleSliver extends StatelessWidget {
  const ArticleSliver({
    super.key,
    required this.articles,
    required this.onTap,
    this.grid = false,
  });

  final List<Article> articles;
  final void Function(Article) onTap;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        Widget card(BuildContext _, int i) =>
            ArticleCard(article: articles[i], onTap: () => onTap(articles[i]));
        if (grid) {
          // Altura da célula = imagem 16:9 + texto escalado pelo TextScaler.
          final cols = (constraints.crossAxisExtent / 400).ceil();
          final cellWidth = constraints.crossAxisExtent / cols;
          final styles = Theme.of(context).textTheme;
          final scaler = MediaQuery.textScalerOf(context);
          double line(TextStyle? s) =>
              scaler.scale((s?.fontSize ?? 14) * (s?.height ?? 1.5));
          final textHeight =
              2 * line(styles.titleMedium) +
              line(styles.bodySmall) +
              4 + // espaço entre título e fonte
              24 + // padding do texto
              16 + // margem do cartão
              2; // folga
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent: (cellWidth - 16) * 9 / 16 + textHeight,
            ),
            delegate: SliverChildBuilderDelegate(
              card,
              childCount: articles.length,
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            card,
            childCount: articles.length,
          ),
        );
      },
    );
  }
}

/// Mensagem centrada (vazio/erro) com botão opcional de tentar de novo.
class StatusMessage extends StatelessWidget {
  const StatusMessage({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(message, textAlign: TextAlign.center),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onRetry,
                child: Text(tr('Tentar de novo', 'Try again')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Corpo comum dos ecrãs: carregamento, erro, vazio ou lista com puxar para atualizar.
/// [header] são slivers extra antes da lista (ex.: cabeçalho da Home).
class ArticleFeed extends StatelessWidget {
  const ArticleFeed({
    super.key,
    required this.loading,
    required this.error,
    required this.articles,
    required this.emptyMessage,
    required this.onRetry,
    required this.onTap,
    this.header = const [],
    this.sections,
  });

  final bool loading;
  final String? error;
  final List<Article> articles;
  final String emptyMessage;
  final Future<void> Function() onRetry;
  final void Function(Article) onTap;
  final List<Widget> header;

  /// Se existir, substitui a lista única: título da secção + notícias.
  final List<(String, List<Article>)>? sections;

  @override
  Widget build(BuildContext context) {
    // Só o 1.º carregamento (sem lista) troca o ecrã por um spinner.
    if (loading && articles.isEmpty) {
      return Center(
        child: CircularProgressIndicator(
          semanticsLabel: tr('A carregar', 'Loading'),
        ),
      );
    }
    final secs = sections ?? [('', articles)];
    final message = error ?? (articles.isEmpty ? emptyMessage : null);
    // Mesma árvore nas duas orientações (o scroll mantém-se ao rodar).
    return OrientationBuilder(
      builder: (context, orientation) => RefreshIndicator(
        onRefresh: onRetry,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            ...header,
            if (message != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: StatusMessage(message: message, onRetry: onRetry),
              )
            else
              for (final (title, list) in secs)
                if (list.isNotEmpty) ...[
                  if (title.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ArticleSliver(
                    articles: list,
                    onTap: onTap,
                    grid: orientation == Orientation.landscape,
                  ),
                ],
          ],
        ),
      ),
    );
  }
}
