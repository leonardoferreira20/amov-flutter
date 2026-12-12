# Fases do U-Fetch (F0–F10)

Cartões usados por `/fase Fn` e `/checkpoint Fn`. Mudar um cartão = replanear no plan mode (Diretor) e aprovar.

## Regras comuns
- Fim de fase = `flutter analyze` sem erros + `flutter test` verde + checklist ao vivo pelo dono da fase + notas em
  `docs/relatorio/notas.md` + commits aprovados (agente `commits`) + push só com "sim".
- Todos os ecrãs tratam a rotação com `OrientationBuilder`, como na aula P14 (D76): portrait → `Column`/lista,
  landscape → `Row`/grelha. As listas têm puxar para atualizar, também quando estão vazias ou com erro (D78).
- Pontos de integração: IP1 = fim da F2 (base no `main`; as trilhas nascem daí); IP2 = F8.
- Calendário previsto: seg 7 F0–F2 · ter 8 e qua 9 trilhas A e B · qui 10 F7–F8 · sex 11 F9 · sáb 12 F10 ·
  dom 13 entrega.
- `.gitignore` e `config/api_keys.example.json` já foram criados no setup.

## F0 — Base do projeto
- **Objetivo:** preparar o projeto para as trilhas.
- **Dono:** Leonardo · **Branch:** `main` · **Depende de:** 1.º push (João).
- **Tarefas e ficheiros:** label "U-Fetch", permissão INTERNET e `<queries>` (url_launcher, Android 11+) em
  `android/app/src/main/AndroidManifest.xml`; dependências previstas no `pubspec.yaml` (http, shared_preferences,
  url_launcher; versões escolhidas na fase); pastas `lib/{models,screens,services,utils,widgets}`; substituir o teste
  do contador em `test/`.
- **Feito quando:** a app arranca com um ecrã vazio "U-Fetch".
- **Testes:** smoke test (a app arranca) / ao vivo: arranque no emulador.
- **Commits previstos:** `chore(F0): nome e permissões Android` · `chore(F0): dependências` ·
  `chore(F0): estrutura de pastas e teste base`.

## F1 — Firebase
- **Objetivo:** ligar a app ao Firebase com utilizador anónimo e regras do Firestore por UID.
- **Dono:** Leonardo (+ João na consola, se preciso) · **Branch:** `main` · **Depende de:** F0.
- **Tarefas e ficheiros:** na consola (humano): projeto Firebase no plano Spark, provider "Anonymous" e Firestore;
  `firebase login` + `flutterfire configure` (Android + web) → `lib/firebase_options.dart`; dependências
  firebase_core, firebase_auth, cloud_firestore; em `lib/main.dart`: `Firebase.initializeApp(options:
  DefaultFirebaseOptions.currentPlatform)` e `signInAnonymously()` no arranque; `firestore.rules` com
  `users/{userId}/favorites/{id}` e `request.auth != null && request.auth.uid == userId`, publicadas na consola.
- **Feito quando:** o UID aparece no log de debug e as regras estão publicadas.
- **Testes:** — / ao vivo: arranque e utilizador anónimo visível na consola (Authentication).
- **Commits previstos:** `feat(F1): Firebase e autenticação anónima` · `docs(F1): regras do Firestore`.

## F2 — Contratos (IP1)
- **Objetivo:** criar os contratos partilhados para as duas trilhas trabalharem em paralelo.
- **Dono:** Leonardo · **Branch:** `main` · **Depende de:** F0 (a F1 pode ser antes ou depois).
- **Tarefas e ficheiros:** `lib/models/article.dart` (`Article`: fromGNews, toMap/fromMap);
  `lib/models/news_category.dart` (`NewsCategory` + lista local; cada categoria aponta para uma categoria GNews ou
  para um termo de pesquisa, p. ex. Política e Cultura); `lib/services/` com as assinaturas de `NewsService` +
  `NewsException`, `FavoritesController` e `SettingsController`; `lib/utils/routes.dart`; `lib/utils/i18n.dart`
  (`tr(pt, en)`, PT por omissão); `lib/main.dart` com `MaterialApp` + BottomNavigationBar e 4 separadores vazios.
- **Feito quando:** os contratos compilam e os 4 separadores navegam.
- **Testes:** unit — parsing de `Article` com JSON de exemplo da GNews / ao vivo: navegar nos 4 separadores.
- **Commits previstos:** `feat(F2): modelos` · `feat(F2): contratos dos serviços` · `feat(F2): navegação base`.
- **No fim:** cada um cria a sua trilha a partir do `main` atualizado.

## F3 — Serviço GNews (Trilha A)
- **Objetivo:** `NewsService` real.
- **Dono:** João · **Branch:** `trilha-a` · **Depende de:** F2.
- **Tarefas e ficheiros:** `lib/services/news_service.dart`: top-headlines e search com header `X-Api-Key`,
  `lang`/`country` pt|en; erros sem internet, 401/403 (chave ou quota), 429, 5xx e JSON inválido → `NewsException`
  com mensagem; no máximo 1 pedido/s. Testes em `test/services/`.
- **Feito quando:** todos os erros são tratados sem crash.
- **Testes:** unit com `MockClient` / ao vivo: 1 pedido real.
- **Commits previstos:** `feat(F3): serviço GNews` · `test(F3): testes do serviço GNews`.

## F4 — Home, lista por categoria e pesquisa (Trilha A)
- **Objetivo:** RF1, RF3 e RF6.
- **Dono:** João · **Branch:** `trilha-a` · **Depende de:** F3.
- **Tarefas e ficheiros:** `lib/screens/home_screen.dart` (nome e imagem da app, destaques e recentes num só pedido);
  `category_news_screen.dart` (lista por categoria, com atualizar); `search_screen.dart` (pesquisa por palavra com
  filtro de idioma; mensagem "sem resultados"); `lib/widgets/article_card.dart`.
- **Feito quando:** os três ecrãs mostram notícias, estado vazio e erro.
- **Testes:** widget tests com serviço falso / ver no emulador.
- **Commits previstos:** `feat(F4): home` · `feat(F4): lista por categoria` · `feat(F4): pesquisa`.

## F5 — Detalhe da notícia (Trilha A)
- **Objetivo:** RF4.
- **Dono:** João · **Branch:** `trilha-a` · **Depende de:** F3 (a F6 para o favorito real).
- **Tarefas e ficheiros:** `lib/screens/detail_screen.dart`: título, imagem, resumo, conteúdo parcial, fonte, autor
  (= `source.name`), data e hora, link para o original (url_launcher), botão de favorito via `FavoritesController`.
- **Feito quando:** o detalhe mostra todos os campos e abre o original.
- **Testes:** widget test / ao vivo: abrir o link no emulador.
- **Commits previstos:** `feat(F5): detalhe da notícia` · `feat(F5): abrir notícia original`.

## F6 — Favoritos (Trilha B)
- **Objetivo:** RF5.
- **Dono:** Leonardo · **Branch:** `trilha-b` · **Depende de:** F1 e F2.
- **Tarefas e ficheiros:** `lib/services/favorites_repository.dart` (`FavoritesController` real no Firestore em
  `users/{uid}/favorites/{id}`, com dados suficientes para mostrar o favorito sem a API; imagens não são preservadas);
  `lib/screens/favorites_screen.dart` (lista e remover; `OrientationBuilder` e puxar para atualizar com
  `favorites.load`; pode reutilizar o `ArticleFeed`).
- **Feito quando:** os favoritos persistem entre sessões.
- **Testes:** unit com repositório falso / ao vivo: fechar e reabrir a app.
- **Commits previstos:** `feat(F6): repositório de favoritos` · `feat(F6): ecrã de favoritos`.

## F7 — Categorias e Configurações (Trilha B)
- **Objetivo:** RF2 e RF7.
- **Dono:** Leonardo · **Branch:** `trilha-b` · **Depende de:** F2.
- **Tarefas e ficheiros:** `lib/screens/categories_screen.dart` (lista local; abrir a lista da categoria;
  mostrar/ocultar categorias guardado em shared_preferences); `lib/screens/settings_screen.dart` e
  `lib/services/settings_controller.dart` (idioma PT/EN guardado; 1.º arranque em PT); `OrientationBuilder` onde o
  layout muda (ex.: categorias em grelha no landscape).
- **Feito quando:** categorias visíveis e idioma mantêm-se depois de reabrir a app.
- **Testes:** unit com armazenamento em memória / ao vivo: mudar idioma e reabrir.
- **Commits previstos:** `feat(F7): categorias` · `feat(F7): configurações e idioma`.

## F8 — Integração (IP2)
- **Objetivo:** juntar as trilhas A e B no `main`.
- **Dono:** Leonardo · **Branch:** `main` · **Depende de:** F3–F7.
- **Tarefas e ficheiros:** merge de `trilha-a` e `trilha-b` (com aprovação); ligar o favorito do detalhe e a lista da
  categoria; resolver conflitos em `lib/main.dart` e nas rotas; `debugShowCheckedModeBanner: false` no `MaterialApp`
  (D77); no merge, aceitar a remoção de `ios/ linux/ macos/ windows/` (D75).
- **Feito quando:** o percurso completo funciona sem erros.
- **Testes:** todos os testes / ao vivo: percurso completo no telemóvel.
- **Commits previstos:** merge + `fix(F8): integração das trilhas`.

## F9 — Landscape, tablet, robustez e acessibilidade
- **Objetivo:** RT4 e RT5.
- **Dono:** ambos, cada um nos seus ecrãs · **Branch:** a definir no fim da F8 · **Depende de:** F8.
- **Tarefas e ficheiros:** portrait, landscape e tablet sem perder funções; mensagens de erro; `Semantics` e tooltips;
  todos os textos com `tr()`.
- **Replaneado a 12/12 (aula P14) — parte do João, na `trilha-a`:**
  F9.1 apagar `ios/ linux/ macos/ windows/` (D75; feito no replaneamento, falta o commit).
  F9.2 `lib/widgets/article_card.dart`: `OrientationBuilder` no `ArticleFeed` à volta do `RefreshIndicator`, com
  `grid: orientation == Orientation.landscape` no `ArticleSliver` (no lugar de `crossAxisExtent >= 600`; o
  `SliverLayoutBuilder` fica só para a altura das células) e a mesma árvore nas duas orientações, para o scroll se
  manter (teste X9); vazio e erro dentro do mesmo `RefreshIndicator` + `CustomScrollView` (`...header`,
  `SliverFillRemaining(hasScrollBody: false, child: StatusMessage(...))`), para puxar sem notícias (D76, D78).
  F9.3 `lib/screens/detail_screen.dart`: `LayoutBuilder` + `maxWidth >= 700` → `OrientationBuilder` (landscape →
  `Row(imagem | texto)`, portrait → `Column`).
  F9.4 `lib/screens/search_screen.dart`: landscape → `Row(painel com campo e chips, com scroll | resultados com
  flex 2)`, como no diapositivo 10; portrait → a `Column` atual.
  Testes mudados de forma explícita: F4-T7 em `test/screens/f4_extra_test.dart` (limite 599/600 px → portrait =
  lista, landscape = grelha); `test/widgets/article_sliver_test.dart` (`grid: true` na grelha, "lista por omissão");
  só o nome do teste "largura larga…" em `test/screens/f4_screens_test.dart`. Testes novos: puxar no vazio e no erro
  volta a pedir; Pesquisa em landscape com o campo ao lado dos resultados; Detalhe com a imagem ao lado (landscape) e
  por cima (portrait). Efeito aceite: tablet em portrait em lista de 1 coluna e detalhe em coluna.
- **Feito quando:** todos os ecrãs passam nos tamanhos de telemóvel e tablet, nas duas orientações.
- **Testes:** widget tests em tamanhos de telemóvel e tablet (`tester.view.physicalSize`) / ao vivo: rodar o ecrã,
  puxar para atualizar, emulador tablet, modo avião.
- **Commits previstos:** `fix(F9): landscape e tablet` · `fix(F9): erros e acessibilidade` ·
  `chore(F9): só Android e web` · `fix(F9): rotação com OrientationBuilder e puxar para atualizar`.

## F10 — Entrega e relatório
- **Objetivo:** ZIP `AMOV.Flutter.2627.<n1>.<n2>.zip` pronto.
- **Dono:** Leonardo + ambos · **Branch:** `main` · **Depende de:** F9.
- **Tarefas e ficheiros:** `README.md` com instruções; no ZIP, `config/api_keys.json` com a chave de um de nós +
  instruções; apagar `/web` (as outras saíram na F9, D75) e `flutter clean`; relatório final (cópia do .docx anterior
  editada com a skill docx na app desktop; PDF exportado no Word).
- **Feito quando:** o ZIP instala e corre a partir de uma cópia limpa.
- **Testes:** `flutter test` final / ao vivo: instalar a partir do ZIP limpo.
- **Commits previstos:** `docs(F10): instruções de execução` · `chore(F10): preparar entrega`.
