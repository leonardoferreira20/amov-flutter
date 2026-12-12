import 'package:material_ui/material_ui.dart';

import '../models/news_category.dart';
import '../services/settings_controller.dart';
import '../utils/i18n.dart';
import '../utils/routes.dart';

/// Categorias visíveis (sem Scaffold: o _MainShell tem o único Scaffold).
/// Portrait = lista, landscape = grelha (D76).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.settings});

  final SettingsController settings;

  void _open(BuildContext context, NewsCategory category) {
    Navigator.pushNamed(context, Routes.categoryNews, arguments: category);
  }

  void _showPanel(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _VisibilityPanel(settings: settings),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final visible = settings.visibleCategories;
        // Botão fixo no topo: fica sempre à mão, mesmo com a lista longa.
        return Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: TextButton.icon(
                  icon: const Icon(Icons.tune),
                  label: Text(tr('Mostrar/ocultar', 'Show/hide')),
                  onPressed: () => _showPanel(context),
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? _AllHidden(onShowPanel: () => _showPanel(context))
                  : OrientationBuilder(
                      builder: (context, orientation) =>
                          _list(context, visible, orientation),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _list(
    BuildContext context,
    List<NewsCategory> items,
    Orientation orientation,
  ) {
    if (orientation == Orientation.portrait) {
      return ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: items.length,
        itemBuilder: (_, i) => ListTile(
          leading: Icon(items[i].icon),
          title: Text(items[i].name),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, items[i]),
        ),
      );
    }
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 110 * scale,
      ),
      itemCount: items.length,
      // Um só nó semântico por cartão: botão com o nome da categoria.
      itemBuilder: (_, i) => Semantics(
        button: true,
        excludeSemantics: true,
        label: items[i].name,
        onTap: () => _open(context, items[i]),
        child: Card(
          clipBehavior:
              Clip.antiAlias, // o efeito do toque fica dentro dos cantos
          child: InkWell(
            onTap: () => _open(context, items[i]),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(items[i].icon, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    items[i].name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AllHidden extends StatelessWidget {
  const _AllHidden({required this.onShowPanel});

  final VoidCallback onShowPanel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                tr(
                  'Todas as categorias estão ocultas.',
                  'All categories are hidden.',
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onShowPanel,
              child: Text(
                tr('Mostrar/ocultar categorias', 'Show/hide categories'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisibilityPanel extends StatelessWidget {
  const _VisibilityPanel({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                tr('Categorias visíveis', 'Visible categories'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in newsCategories)
                    SwitchListTile(
                      secondary: Icon(c.icon),
                      title: Text(c.name),
                      value: settings.isVisible(c),
                      onChanged: (v) => settings.setVisible(c, v),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
