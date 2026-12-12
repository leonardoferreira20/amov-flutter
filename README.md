# AMOV Flutter

João Carvalho e Leonardo Matos Ferreira

## U-Fetch

App Flutter de notícias (Arquiteturas Móveis, ISEC 2026/27): notícias da GNews por categoria, pesquisa, detalhe,
favoritos no Firebase Firestore, português e inglês, portrait e landscape.

- Chave da GNews: copiar `config/api_keys.example.json` para `config/api_keys.json` (fica fora do git) e correr com
  `flutter run --dart-define-from-file=config/api_keys.json`.
- Plano, quadro e decisões: `docs/orquestracao/`.
- Setup do ambiente (Claude Code, plugins): `docs/SETUP.md`.

As instruções finais de execução para a entrega entram neste ficheiro na F10.

Configuração GNews atual (D79, 12/12/2026): chave definida diretamente em lib/services/news_service.dart; o argumento --dart-define-from-file acima deixa de ser necessário. Autenticação com apikey no URL para evitar o preflight CORS no Chrome.
