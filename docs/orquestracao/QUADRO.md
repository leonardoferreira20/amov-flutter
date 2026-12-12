# Quadro do U-Fetch

Cada pessoa edita só as linhas das suas fases. Estados: por começar · em curso · bloqueada · feita.
A skill `fase` marca "em curso"; a skill `checkpoint` marca "feita".

## Fases

| Fase | Dono | Branch | Estado | Notas |
|---|---|---|---|---|
| F0 Base do projeto | Leonardo | `main` | feita | 10 testes; rodar o ecrã coberto pelo teste F0-T4 |
| F1 Firebase | Leonardo (+ João na consola, se preciso) | `main` | feita | 80 testes; checklist 6/6 OK; 3 achados do review adiados para a F6 |
| F2 Contratos (IP1) | Leonardo | `main` | feita | 70 testes; checklist 6/6 OK; no fim, cada um cria a sua trilha a partir do `main` |
| F3 Serviço GNews | João | `trilha-a` | feita | 108 testes; pedido real à GNews OK; 2 achados importantes do review corrigidos |
| F4 Home, lista e pesquisa | João | `trilha-a` | feita | 139 testes; checklist ao vivo por fazer (ecrãs ainda não ligados no `main.dart`); idioma na Home/categoria fica para a integração |
| F5 Detalhe | João | `trilha-a` | feita | 164 testes; checklist ao vivo por fazer (rota `detail` por registar no `main.dart`); esquema do url só http/https |
| F6 Favoritos | Leonardo | `trilha-b` | feita | 112 testes; checklist no Chrome 6 OK + 1 adiado (1.º arranque sem rede → Android na F8); 3 pendências da F1 resolvidas; review: 1 corrigido, 2 limitações, 1 para a F8 |
| F7 Categorias e Configurações | Leonardo | `trilha-b` | feita | 157 testes; checklist no Chrome 7/7 OK (reabrir a sério → Android na F8); review: 3 corrigidos, 2 para a F8 (rota provisória, `OrientationBuilder`) |
| F8 Integração (IP2) | Leonardo | `main` | feita | 338 testes; merges A e B; ecrãs e rotas ligados; checklist no emulador Android 9/9 OK (inclui reabrir e 1.º arranque sem rede); review: 1 corrigido, 2 limitações |
| F9 Landscape, tablet, robustez | ambos (cada um nos seus ecrãs) | João: `trilha-a` (já no `main`); Leonardo: `main` | feita | João: F9.1–F9.5 (241 testes; `OrientationBuilder` no feed, detalhe e Pesquisa; puxar no vazio e no erro). Leonardo: F9.6–F9.9 (Configurações com `OrientationBuilder`; acessibilidade em Favoritos e Categorias; tamanhos) — 403 testes. Checklist: rodar e sem rede pela da F8 (Android); na web OK nos ecrãs sem GNews (CORS bloqueia as notícias na web); detalhe, Favoritos com dados e TalkBack ao vivo por ver (cobertos por testes). Review: 1 corrigido, 2 sem mudança |
| F10 Entrega e relatório | Leonardo + ambos | `main` | em curso | Tarefas F10.1–F10.6 aprovadas; rascunho do relatório todo pelo Claude; figuras capturadas pelo Leonardo; ZIP com `docs/orquestracao`, `docs/relatorio`, `.claude/` e `CLAUDE.md`, sem os PDFs das aulas nem o .docx antigo; `web/` e `flutter clean` só na cópia do ZIP |

## Mapa de donos (pasta/ficheiro → dono)

| Pasta / ficheiro | Dono | Regra |
|---|---|---|
| `lib/main.dart`, `pubspec.yaml`, `lib/models/`, `lib/utils/routes.dart`, `lib/utils/i18n.dart` | Leonardo (Integrador) | só ele altera; os outros pedem-lhe |
| `lib/firebase_options.dart`, `firestore.rules`, `android/` | Leonardo | |
| `lib/services/news_service.dart` | João (contrato criado na F2 pelo Leonardo) | |
| `lib/screens/home_screen.dart`, `category_news_screen.dart`, `search_screen.dart`, `detail_screen.dart`, `lib/widgets/article_card.dart` | João | |
| `lib/services/favorites_repository.dart`, `lib/services/settings_controller.dart` | Leonardo | |
| `lib/screens/favorites_screen.dart`, `categories_screen.dart`, `settings_screen.dart` | Leonardo | |
| `test/` | o dono do ficheiro testado | |
| `docs/orquestracao/QUADRO.md` | cada um nas linhas das suas fases | |
| `docs/relatorio/notas.md` | ambos, no capítulo da sua fase | |
| `CLAUDE.md`, `.claude/` | ambos, só com acordo dos dois | o terminal pede autorização |

## Correção após F9 — 12/12/2026
- D79: autenticação GNews por parâmetro apikey e chave no serviço a pedido do utilizador. Validado: 403 testes passaram, flutter analyze sem problemas e notícias carregadas no Chrome. Testes de navegação usam chave vazia injetada para não aceder à API real.
