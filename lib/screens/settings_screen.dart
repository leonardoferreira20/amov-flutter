import 'package:material_ui/material_ui.dart';

import '../services/settings_controller.dart';
import '../utils/i18n.dart';

/// Configurações: idioma e "Sobre" (sem Scaffold: o _MainShell tem o único).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return OrientationBuilder(
          builder: (context, orientation) {
            // Center + ConstrainedBox: o conteúdo não estica em tablet.
            if (orientation == Orientation.landscape) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Row(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: _languageSection(context),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: _aboutSection(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    ..._languageSection(context),
                    const Divider(),
                    ..._aboutSection(),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _languageSection(BuildContext context) => [
    _SectionTitle(tr('Idioma', 'Language')),
    RadioGroup<AppLanguage>(
      groupValue: settings.language,
      onChanged: (lang) {
        if (lang != null) settings.setLanguage(lang);
      },
      child: const Column(
        children: [
          RadioListTile<AppLanguage>(
            value: AppLanguage.pt,
            title: Text('Português'),
          ),
          RadioListTile<AppLanguage>(
            value: AppLanguage.en,
            title: Text('English'),
          ),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        tr(
          'A escolha fica guardada e é usada nos próximos arranques.',
          'Your choice is saved and used next time you open the app.',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
  ];

  List<Widget> _aboutSection() => [
    _SectionTitle(tr('Sobre', 'About')),
    ListTile(
      title: const Text('U-Fetch'),
      subtitle: Text(
        tr('Notícias de várias áreas temáticas.', 'News from several topics.'),
      ),
    ),
    ListTile(
      title: Text(
        tr(
          'Notícias fornecidas pela GNews (gnews.io).',
          'News provided by GNews (gnews.io).',
        ),
      ),
    ),
    ListTile(
      title: Text(
        tr(
          'Feito por João e Leonardo · Arquiteturas Móveis, ISEC 2026/27',
          'Made by João and Leonardo · Mobile Architectures, ISEC 2026/27',
        ),
      ),
    ),
  ];
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
