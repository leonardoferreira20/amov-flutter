import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../services/favorites_repository.dart';
import '../utils/i18n.dart';
import '../widgets/article_card.dart';

/// Abre [url] fora da app; devolve false se não conseguir.
typedef UrlLauncher = Future<bool> Function(Uri url);

Future<bool> _defaultLauncher(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// Detalhe de uma notícia (RF4). O argumento da rota é o [Article].
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.article,
    required this.favorites,
    this.launcher = _defaultLauncher,
  });

  final Article article;
  final FavoritesController favorites;
  final UrlLauncher launcher;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _opening = false;

  Future<void> _toggleFavorite() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.favorites.toggle(widget.article);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Não foi possível atualizar os favoritos.',
              'Could not update favorites.',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _openOriginal() async {
    if (_opening) return; // ignora toques enquanto abre
    _opening = true;
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      final uri = Uri.tryParse(widget.article.url);
      // O url vem da API: só http/https (Uri já põe o esquema em minúsculas).
      if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
        ok = await widget.launcher(uri);
      }
    } catch (_) {
      ok = false;
    } finally {
      _opening = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Não foi possível abrir a notícia original.',
              'Could not open the original article.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.article;
    final theme = Theme.of(context);
    final placeholder = Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, size: 48),
    );
    final image = a.image;
    final imageWidget = AspectRatio(
      aspectRatio: 16 / 9,
      child: image == null
          ? placeholder
          : Image.network(
              image,
              fit: BoxFit.cover,
              semanticLabel: a.title,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
    // A GNews corta o conteúdo com "… [2563 chars]": tira o marcador.
    final content = a.content
        .replaceFirst(RegExp(r'\s*…?\s*\[\d+ chars\]\s*$'), '')
        .trim();
    final source = a.sourceName.isEmpty ? '-' : a.sourceName;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(a.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '${tr('Fonte', 'Source')}: $source',
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          '${tr('Autor', 'Author')}: $source',
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          '${tr('Publicado em', 'Published')}: ${formatArticleDate(a.publishedAt)}',
          style: theme.textTheme.bodySmall,
        ),
        if (a.description.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(a.description, style: theme.textTheme.titleMedium),
        ],
        if (content.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(content, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _openOriginal,
          icon: const Icon(Icons.open_in_new),
          label: Text(tr('Abrir notícia original', 'Open original article')),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Notícia', 'Article')),
        actions: [
          ListenableBuilder(
            listenable: widget.favorites,
            builder: (context, _) {
              final fav = widget.favorites.isFavorite(a.id);
              return IconButton(
                icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                tooltip: fav
                    ? tr('Remover dos favoritos', 'Remove from favorites')
                    : tr('Adicionar aos favoritos', 'Add to favorites'),
                onPressed: _toggleFavorite,
              );
            },
          ),
        ],
      ),
      // Sem tapar os botões do Android (barra do sistema por baixo).
      body: SafeArea(
        top: false,
        child: OrientationBuilder(
          builder: (context, orientation) {
            final wide = orientation == Orientation.landscape;
            return SingleChildScrollView(
              // Espaço extra em baixo: o botão sobe bem acima dos botões do Android.
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: imageWidget),
                            const SizedBox(width: 24),
                            Expanded(child: text),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            imageWidget,
                            const SizedBox(height: 16),
                            text,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
