# Tabelas do relatório (F10)

Tabelas 1–3 da lista "Tabelas a preencher" de `notas.md`, para o relatório final. Requisitos numerados pela ordem do
enunciado: RF1–RF8 (secção I) e RT1–RT5 (secção II).

## Tabela 1 — Requisitos → implementação

| Req. | Requisito (enunciado) | Onde está implementado | Testes principais |
|---|---|---|---|
| RF1 | Ecrã inicial: nome "U-Fetch", elemento gráfico, destaques e recentes (imagem, título, resumo, data); acesso a categorias e favoritos | `lib/screens/home_screen.dart` (`HomeScreen`: um só pedido à GNews; os 3 primeiros são os destaques e os restantes os recentes, por data; ícone `Icons.newspaper`); `lib/widgets/article_card.dart` (`ArticleCard`, `ArticleFeed`); `lib/main.dart` (`_MainShell` com `BottomNavigationBar`) | `test/screens/f4_screens_test.dart`, `f4_extra_test.dart`, `f9_robustez_test.dart`, `test/f8_integracao_test.dart` |
| RF2 | Categorias temáticas definidas localmente; cada uma abre a sua lista | `lib/models/news_category.dart` (11 categorias; Política e Cultura por termo de pesquisa PT/EN); `lib/screens/categories_screen.dart` (lista/grelha, painel "Mostrar/ocultar"); `lib/screens/category_news_screen.dart` | `test/models/news_category_test.dart`, `test/screens/categories_screen_test.dart`, `f7_extra_test.dart` |
| RF3 | Lista de notícias de uma API REST (id, title, description, content, image, source, author, publishedAt, url); atualizar; pesquisar | `lib/services/news_service.dart` (GNews v4: `topHeadlines`, `search`, `forCategory`); `lib/models/article.dart` (`Article.fromGNews`; id = url codificado; autor = `source.name`); `ArticleFeed` com `RefreshIndicator` e botão Atualizar na categoria | `test/models/article_test.dart`, `test/services/news_service_test.dart`, `test/widgets/article_feed_refresh_test.dart` |
| RF4 | Detalhe: título, imagem, resumo, conteúdo, fonte, autor, data/hora, ligação ao original, favorito | `lib/screens/detail_screen.dart` (`DetailScreen`; `launchUrl` só para http/https; coração ligado ao `FavoritesController`; conteúdo parcial sem o marcador "[N chars]") | `test/screens/detail_screen_test.dart`, `f5_extra_test.dart`, `f5_scheme_test.dart`, `detail_orientation_test.dart` |
| RF5 | Favoritos: adicionar e remover; guardados e recuperados entre sessões, sem depender da API | `lib/services/favorites_repository.dart` (`FirestoreFavoritesRepository` em `users/{uid}/favorites/{id}` com `Article.toMap()` + `savedAt`; `FavoritesController`); `lib/screens/favorites_screen.dart` (remover com "Anular"; abre o detalhe); `firestore.rules` | `test/services/favorites_controller_test.dart`, `favorites_from_docs_test.dart`, `test/screens/favorites_screen_test.dart`, `test/firebase/f6_regras_test.dart` |
| RF6 | Pesquisa por palavras-chave, por categoria e filtro de idioma; indicação sem resultados | `lib/screens/search_screen.dart` (`ChoiceChip` PT/EN, "Sem resultados."); abre pela lupa da barra do separador Início (`lib/main.dart`) | `test/screens/f4_screens_test.dart`, `search_orientation_test.dart`, `f9_robustez_test.dart` |
| RF7 | Configurações; PT e EN; idioma inicial do dispositivo; mudar, guardar e atualizar a interface | `lib/screens/settings_screen.dart` (`RadioGroup` Português/English); `lib/services/settings_controller.dart` (shared_preferences, chave `language`); `lib/utils/i18n.dart` (`tr(pt, en)`); `ListenableBuilder` à volta do `MaterialApp` em `lib/main.dart`. Desvio consciente: o 1.º arranque é sempre em PT (D24) | `test/services/settings_controller_test.dart`, `settings_persistence_test.dart`, `test/screens/settings_screen_test.dart`, `test/utils/i18n_test.dart` |
| RF8 | Navigator entre ecrãs; opcionalmente `BottomNavigationBar` (Home, Categorias, Favoritos, Configurações) | `lib/main.dart` (`BottomNavigationBar` + `IndexedStack`; `MaterialApp(routes: ...)`; `_RouteArg<T>` verifica o argumento); `lib/utils/routes.dart` (`Navigator.pushNamed` para categoria, pesquisa e detalhe) | `test/navigation_test.dart`, `test/f8_integracao_test.dart`, `test/f8_extra_test.dart` |
| RT1 | Flutter e Dart; código em componentes, separação de responsabilidades | `lib/{models,screens,services,utils,widgets}`; serviços injetados pelo construtor do `UFetchApp` (falsos nos testes); estado com `setState` e `ChangeNotifier` | `test/base/f0_ficheiros_test.dart`, `test/contratos/f2_contratos_extra_test.dart` |
| RT2 | Pedidos HTTP → objetos Dart; erros de comunicação, respostas inválidas, sem resultados; chave fora do código público | `NewsService` (`http.Client`, parâmetro `apikey` no URL (D79), timeout de 15 s, 1 pedido/s, `NewsException` PT/EN para sem chave, sem rede, 401/403, 429, 5xx e JSON inválido); chave em `config/api_keys.json` (fora do git) lida com `--dart-define-from-file` (D80) | `test/services/news_service_test.dart`, `news_service_extra_test.dart`, `news_service_contract_test.dart` |
| RT3 | Persistência de favoritos, lista de categorias e idioma | Cloud Firestore (favoritos, por UID anónimo); shared_preferences (`language` e `hiddenCategories`); `firestore.rules` (só o dono; valida chaves, tipos e tamanhos) | `test/services/settings_persistence_test.dart`, `f6_extra_test.dart`, `f7_extra_test.dart`, `test/firebase/f6_regras_test.dart` |
| RT4 | Portrait e landscape sem perda de informação; componentes ajustam-se ao espaço | `OrientationBuilder` (D76) no `ArticleFeed`, `DetailScreen`, `SearchScreen`, `FavoritesScreen`, `CategoriesScreen` e `SettingsScreen`: portrait → lista/`Column`, landscape → grelha/`Row`; altura das células acompanha o tamanho do texto | `test/screens/f9_tamanhos_test.dart`, `f9_tamanhos_leonardo_test.dart`, `f9_configuracoes_test.dart`, `test/widgets/article_sliver_test.dart` |
| RT5 | Tratamento de erros sem encerramento; mensagens adequadas; acessibilidade | `StatusMessage` com "Tentar de novo"; puxar para atualizar também no vazio e no erro (D78); SnackBar quando um refresh falha; qualquer exceção → "Ocorreu um erro inesperado."; `Semantics` (cartões como um só botão, `liveRegion` nas mensagens), `semanticLabel` nas imagens, tooltips | `test/screens/f9_robustez_test.dart`, `f9_acessibilidade_test.dart`, `f9_favoritos_a11y_test.dart`, `f9_categorias_a11y_test.dart` |

## Tabela 2 — Siglas e acrónimos

| Sigla | Significado |
|---|---|
| a11y | *Accessibility* (acessibilidade) |
| AGP | *Android Gradle Plugin* |
| AMOV | Arquiteturas Móveis |
| API | *Application Programming Interface* |
| APK | *Android Package* |
| CORS | *Cross-Origin Resource Sharing* |
| DEIS | Departamento de Engenharia Informática e de Sistemas |
| EN | Inglês |
| HTTP | *Hypertext Transfer Protocol* |
| IP1, IP2 | Pontos de integração 1 e 2 (fim da F2 e F8) |
| ISEC | Instituto Superior de Engenharia de Coimbra |
| JDK | *Java Development Kit* |
| JSON | *JavaScript Object Notation* |
| PDF | *Portable Document Format* |
| PT | Português |
| REST | *Representational State Transfer* |
| RF | Requisito funcional |
| RT | Requisito técnico |
| SDK | *Software Development Kit* |
| UI | *User Interface* (interface gráfica) |
| UID | *User Identifier* (identificador do utilizador no Firebase Auth) |
| URL | *Uniform Resource Locator* |
| ZIP | Formato de arquivo comprimido da entrega |

## Tabela 3 — Testes por fase

Fonte: `docs/relatorio/testes/F0.md`–`F9.md` e capítulo 8 de `notas.md`. "Novos" = testes acrescentados na fase
(implementador + tester + correções do `/code-review`); "Suite" = total no fim da fase, na branch da fase. Todos os
testes são unitários ou de widget; nenhum chama a GNews nem o Firebase reais.

| Fase | Branch | Novos (impl. + tester + review) | Suite | `/code-review` | Checklist ao vivo |
|---|---|---|---|---|---|
| F0 Base | `main` | 10 (1 smoke + 9) | 10 | 4 menores, corrigidos | Android e Chrome: arranque e AppBar OK; rodar coberto por teste |
| F2 Contratos | `main` | 60 (52 + 8) | 70 | 7: 6 corrigidos, 1 sem alteração | Chrome 6/6 |
| F1 Firebase | `main` | 10 (0 + 10) | 80 | 7 menores: 4 corrigidos, 3 para a F6 | Chrome 6/6 |
| F3 Serviço GNews | `trilha-a` | 29 (15 + 10 + 4), −1 do contrato | 108 | 6: 2 importantes corrigidos, 4 sem alteração | 1 pedido real OK |
| F4 Home, lista, pesquisa | `trilha-a` | 31 (17 + 10 + 4) | 139 | 5: 1 importante corrigido, 1 para a F8, 3 sem alteração | Na F8 |
| F5 Detalhe | `trilha-a` | 25 (7 + 9 + 9) | 164 | 5: 1 importante corrigido, 4 sem alteração | Na F8 |
| F9 parte do João | `trilha-a` | 60 (51 + 9) | 224 | 5 menores, sem alteração | Na F8 |
| F9 replaneamento P14 | `trilha-a` | 17 (6 + 10 + 1) | 241 | 4: 1 importante corrigido, 3 sem alteração | Na F8 |
| F6 Favoritos | `trilha-b` | 32 (22 + 10) | 112 | 4: 1 corrigido, 2 limitações, 1 para a F8 | Chrome 6 OK + 1 adiado (Android, F8) |
| F7 Categorias e Configurações | `trilha-b` | 45 (35 + 10) | 157 | 5: 3 corrigidos, 2 para a F8 | Chrome 7/7 |
| F8 Integração | `main` | 20 (10 + 9 + 1); merges: 241 + 157 − 80 = 318 | 338 | 3: 1 corrigido, 2 limitações | Android (emulador) 9/9 |
| F9 parte do Leonardo | `main` | 65 (54 + 10 + 1) | 403 | 3: 1 corrigido, 2 sem alteração | Web OK nos ecrãs sem GNews |

A F1 e a F2 correram em paralelo; a ordem da tabela é a da suite (a F2 fechou com 70 e a F1 com 80). A suite final
tem 403 testes, todos verdes, e `flutter analyze` sem problemas.
