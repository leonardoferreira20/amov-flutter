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
| F9 Landscape, tablet, robustez | ambos (cada um nos seus ecrãs) | a definir no fim da F8 | em curso (parte do João feita) | João: ecrãs da F4 e F5 feitos na `trilha-a` (241 testes; tamanhos, acessibilidade, robustez). Replaneado a 12/12 (aula P14): F9.1 a F9.5 feitas (só Android e web; `OrientationBuilder` no feed, detalhe e Pesquisa; puxar no vazio e no erro; foco da Pesquisa ao rodar). Falta a checklist ao vivo (na F8, quando o `main.dart` ligar os ecrãs) e a parte do Leonardo |
| F10 Entrega e relatório | Leonardo + ambos | `main` | por começar | |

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
