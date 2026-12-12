# Notas do relatório (por capítulo)

No fim de cada fase o `/checkpoint` acrescenta 3–5 linhas no capítulo certo: decisões e porquê, dificuldades,
limitações. Formato de cada nota: `- [Fn] texto`. O relatório final é uma cópia do relatório anterior (.docx) com
este conteúdo (D65). Decisões completas: `docs/orquestracao/DECISOES.md`.

## 1. Introdução

## 2. Requisitos e decisões
- [Setup] Desvio consciente: o 1.º arranque é sempre em PT, em vez do idioma do dispositivo (D24).

## 3. Arquitetura e organização
- [F0] Estrutura `lib/{models,screens,services,utils,widgets}` criada com `.gitkeep`, porque o git não guarda pastas
  vazias (D5).
- [F0] Manifesto Android: nome "U-Fetch"; permissão INTERNET no manifesto principal, porque só existia em
  debug/profile e faltaria no APK de release; `<queries>` VIEW http/https para o url_launcher no Android 11+.
- [F0] Dependências `http ^1.7.0`, `shared_preferences ^2.5.6` e `url_launcher ^6.3.3`, nas versões escolhidas pelo
  `flutter pub add`; as três suportam web (D34).
- [F2] Contratos no `main` antes das trilhas: `Article` em Dart puro (`toMap` só com texto, sem depender do
  Firebase); 11 categorias locais, com Política e Cultura por pesquisa com termo PT/EN (D20); `NewsService` com
  `forCategory` feito e `topHeadlines`/`search` para a F3; `SettingsController` e `FavoritesController`
  (`ChangeNotifier`, em memória até à F6/F7, D22).
- [F2] Navegação base com um só `Scaffold`, `BottomNavigationBar` e `IndexedStack`, para a Home não repetir o pedido
  à GNews ao trocar de separador; os serviços entram no `UFetchApp` pelo construtor, para os testes usarem falsos.
- [F4] Os três ecrãs (Home, lista por categoria e pesquisa) recebem o `NewsService` pelo construtor e partilham o
  `ArticleFeed` (carregamento, erro, vazio, lista e puxar para atualizar), em vez de repetirem a lógica de estados.
  A Home faz um só pedido à GNews: os 3 primeiros são os destaques e o resto os recentes; a pesquisa só dispara ao
  submeter e ignora respostas antigas, para respeitar o limite de 1 pedido/s.
- [F7] `SettingsController` com armazenamento injetado (`SettingsStorage`: em memória nos testes, shared_preferences
  na app), como o `FavoritesRepository`; muda em memória e notifica antes de gravar, para a interface mudar logo. O
  `main()` lê as definições em paralelo com o arranque do Firebase e espera por elas antes do `runApp`, para o 1.º
  ecrã já sair no idioma guardado sem depender do Firebase.
- [F8] Integração (IP2): `merge --no-ff` da `trilha-a` e depois da `trilha-b` no `main`; os conflitos ficaram só no
  quadro e nas notas, porque o `main.dart` só mudou numa trilha. O `main.dart` liga a Home, a lista por categoria, a
  pesquisa e o detalhe com uma só instância de `NewsService` (o limite de 1 pedido/s é por instância) e o
  `FavoritesController` da app; `_RouteArg<T>` verifica o tipo do argumento das rotas e mostra "Conteúdo
  indisponível." em vez de lançar; sem banner DEBUG (D77).

## 4. API de notícias
- [Setup] GNews v4 escolhida em vez da NewsAPI: pt e en, 9 categorias, `id` próprio, pesquisa (D17).
- [Setup] A GNews não devolve autor: mostra-se a fonte (`source.name`).
- [F3] `NewsService` com `http.Client`, relógio, espera e timeout injetáveis, para os testes não chamarem a API nem
  esperarem a sério. O limite de 1 pedido/s reserva o próximo intervalo de forma síncrona, por isso pedidos
  simultâneos também ficam espaçados; o pedido tem timeout de 15 s.
- [F3] A GNews não tem `country=en`: inglês usa `us` e português `pt`; a pesquisa só envia o idioma. Todos os erros
  (sem chave, sem rede, timeout, 401/403, 429, 5xx, outros códigos e JSON inválido) viram `NewsException` com
  mensagem PT/EN e código HTTP. Um artigo inválido é ignorado em vez de deitar abaixo a lista; só falha se todos
  forem inválidos.

## 5. Firebase e persistência
- [F2] Sem `id` da GNews, o id da notícia é o url codificado (`Uri.encodeComponent`), porque o '/' não é válido num
  id de documento do Firestore (`users/{uid}/favorites/{id}`).
- [F1] Firebase ligado com `flutterfire configure` (Android e web) ao projeto `u-fetch-f1c93`, no plano Spark;
  `firebase_options.dart`, `google-services.json` e `firebase.json` vão para o git (D37).
- [F1] Arranque: `Firebase.initializeApp` e login anónimo sem bloquear o `runApp` (`unawaited`), com os erros só no
  log, para a app abrir sem rede; a sessão anónima é reutilizada (mesmo UID depois de reiniciar); o UID só vai para o
  log em debug.
- [F1] Regras do Firestore: só `users/{uid}/favorites/{id}` e só o dono (`request.auth.uid == userId`); tudo o resto
  negado. Publicadas na consola e testadas no laboratório de testes de regras: sem autenticação negado, dono
  permitido, outro UID negado.
- [F6] Favoritos no Firestore em `users/{uid}/favorites/{id}` com o `Article.toMap()` + `savedAt` (hora do servidor),
  para os mostrar sem a API e pela ordem em que foram guardados; documentos corrompidos são ignorados. Gravar e apagar
  não esperam pela confirmação do servidor: o Firestore aplica logo na cache local e envia quando houver rede, para o
  coração e a lista não ficarem presos sem ligação.
- [F6] UID por `authStateChanges()`: o arranque e o repositório partilham um só pedido de login anónimo em curso,
  repetido na vez seguinte se falhou (1.º arranque sem rede); na web espera-se pelo 1.º evento, porque a sessão
  guardada só fica disponível aí.
- [F6] Regras do Firestore passam a validar os favoritos: só as chaves do `toMap()` + `savedAt`, tipos e tamanhos
  máximos, `id` igual ao do documento, url http(s) e `savedAt == request.time`; ler e apagar só o dono. Um teste liga
  a lista de chaves das regras ao `toMap()`, para o modelo e as regras não divergirem.
- [F7] Idioma e categorias no shared_preferences (D3, D20): chaves `language` (código `pt`/`en`) e
  `hiddenCategories` (só as ocultas, para uma categoria nova aparecer visível). Cada chave é lida no seu próprio
  `try`, para uma falha parcial não descartar a outra; falha a ler → PT e tudo visível; falha a gravar → só log, o
  valor fica em memória; se o `SharedPreferences.getInstance()` falhar, a vez seguinte tenta de novo.

## 6. Funcionalidades
- [F5] Detalhe (RF4): título, imagem (placeholder se faltar ou falhar), fonte e autor (a GNews não tem autor, por isso
  o autor é a fonte), data e hora, resumo, conteúdo parcial e botão que abre o original; resumo e conteúdo vazios são
  omitidos. O favorito na barra usa o `FavoritesController` e reflete mudanças feitas fora do ecrã. O lançador do url
  é injetável, para os testes não dependerem do plugin `url_launcher`.
- [F5] O botão só abre urls `http` e `https`: o url vem da API (fonte externa) e sem esta regra um `tel:` ou
  `intent:` abriria outras apps (achado de segurança do `/code-review`).
- [F6] Favoritos (RF5): lista em portrait e grelha em landscape (`OrientationBuilder`, D76), puxar para atualizar
  também no vazio e no erro (D78), remover com "Anular"; com a lista carregada, um refresh falhado só avisa (SnackBar)
  em vez de a esconder. Sem imagens (só texto guardado); abrir o detalhe a partir dos favoritos fica para a F8.
- [F7] Categorias (RF2): só as visíveis, lista em portrait e grelha em landscape (D76); tocar abre
  `Routes.categoryNews` com a categoria (ecrã provisório até à F8, onde entra o `CategoryNewsScreen` do João);
  "Mostrar/ocultar" abre um painel com um interruptor por categoria; com todas ocultas, mensagem e botão.
  Configurações (RF7): Português/English com `RadioGroup` (a app inteira muda logo), nomes das línguas na própria
  língua, títulos de secção como cabeçalho para leitores de ecrã, secção "Sobre"; conteúdo centrado com largura
  máxima, para não esticar no tablet.
- [F8] A Pesquisa abre por uma lupa na barra do separador Início. Tocar num favorito abre o detalhe (sem imagem, só
  o texto guardado); o coração do detalhe usa o mesmo estado, venha da Home, da categoria, da pesquisa ou dos
  Favoritos. Ao mudar o idioma, a Home é recriada e volta a pedir as notícias no idioma novo (chave `(idioma,
  serviço)` no `main.dart`, sem mexer no ecrã do João).

## 7. Interface (línguas, portrait/landscape/tablet, acessibilidade)
- [F2] Idioma: a variável `appLanguage` é a fonte única do `tr` e só o `SettingsController` a muda; um
  `ListenableBuilder` à volta do `MaterialApp` traduz a app inteira quando o idioma muda.
- [F4] Layout: lista abaixo de 600 px de largura e grelha a partir daí (`SliverLayoutBuilder`). A altura das células
  da grelha acompanha o tamanho do texto do sistema, porque os 330 px fixos davam overflow com letra grande (achado do
  `/code-review`); testado a 1.0x, 1.5x e 2.0x.
- [F9] Parte do João (ecrãs da F4 e F5): testes em 4 tamanhos (telemóvel e tablet, portrait e landscape) com letra
  1.0x e 1.5x; só a Home em 360x800 a 1.5x falhava (título com overflow de 26 px), corrigida com `Flexible` e
  `FittedBox`. Acessibilidade: o cartão é um só nó semântico de botão com título, fonte e data, as imagens têm
  `semanticLabel`, o spinner diz "A carregar" e as mensagens de erro e vazio são anunciadas.
- [F9] Robustez: qualquer exceção mostra "Ocorreu um erro inesperado." em vez de ficar a carregar; atualizar mantém a
  lista visível e, se falhar, avisa com uma SnackBar; "Recentes" ordenado por data; o detalhe ignora o toque duplo,
  trata falhas do favorito e tira o marcador "[N chars]" do conteúdo.
- [F9] Rotação como na aula P14 (D76): `OrientationBuilder` em vez da largura (substitui a regra dos 600/700 px da F4 e
  F5). Landscape → grelha, `Row(imagem | texto)` no detalhe e `Row(campo e chips | resultados)` na Pesquisa; portrait
  → lista/`Column`. O `ArticleFeed` mantém a mesma árvore nas duas orientações (o scroll não se perde ao rodar) e o
  vazio e o erro ficam dentro do `RefreshIndicator`, por isso puxar para atualizar funciona sem notícias (D78). O
  campo da Pesquisa tem uma `GlobalKey` para manter o foco e o teclado ao rodar (achado do `/code-review`).
- [F9] Parte do Leonardo (Favoritos, Categorias, Configurações): as Configurações passaram a rodar com
  `OrientationBuilder` (D76): em portrait ficam numa lista e em landscape em `Row(Idioma | Sobre)`, com uma coluna de
  scroll para cada secção (Favoritos e Categorias já eram lista/grelha). Acessibilidade: o cartão dos Favoritos é um só
  nó de botão em todo o cartão ("título. fonte, data", sem ", " solto quando não há fonte), com o Remover como botão à
  parte com tooltip; o cartão da grelha das Categorias é um só botão com o nome; "Todas as categorias estão ocultas."
  é anunciada ao aparecer (`liveRegion`).

## 8. Testes
- [F0] Testes: 9 novos do `tester` + smoke test = 10, todos verdes (`docs/relatorio/testes/F0.md`). Checklist ao
  vivo: arranque sem erros (Android e Chrome) e AppBar "U-Fetch" OK; nome "U-Fetch" e INTERNET confirmados no APK
  com `aapt`; rodar o ecrã não foi feito ao vivo, ficou coberto pelo teste F0-T4 (aceite pelo utilizador).
  `/code-review medium`: 4 achados menores, todos nos testes extra (frágil para a F2, `dart:io` só com aspas
  simples, XML comparado como texto, dependência da pasta atual); todos corrigidos pelo `tester`.
- [F2] Testes: 52 do `implementador` (teste primeiro) + 8 do `tester` = 60 novos; suite com 70, todos verdes
  (`docs/relatorio/testes/F2.md`). Checklist ao vivo no Chrome: 6/6 OK (arranque, 4 separadores, título da AppBar,
  janela larga e estreita, consola sem erros). `/code-review medium`: 7 achados; o importante (duplo toque duplicava
  o favorito) e 5 menores corrigidos com testes; o shell sem `LayoutBuilder` ficou sem alteração por decisão do
  utilizador (a `BottomNavigationBar` mantém-se, D21; a adaptação a tablet fica nos ecrãs e na F9).
- [F1] Testes: 10 novos do `tester` (opções do Firebase, `currentPlatform`, regras, `google-services.json`, Gradle,
  pubspec, `main.dart`); suite com 80, todos verdes (`docs/relatorio/testes/F1.md`). Checklist ao vivo no Chrome:
  6/6 OK (arranque, UID no log, utilizador anónimo na consola, mesmo UID após hot restart, regras publicadas,
  laboratório de regras). `/code-review medium`: 7 achados menores; 4 corrigidos (UID no log só em debug, testes de
  plataforma só na VM, T10 menos frágil, risco do T5 registado) e 3 adiados para a F6 por decisão do utilizador.
- [F6] Testes: 22 do `implementador` (teste primeiro na conversão dos documentos; widget tests do ecrã; regras como
  texto) + 10 do `tester` = 32 novos; suite com 112, todos verdes (`docs/relatorio/testes/F6.md`). Checklist ao vivo
  no Chrome: 6 passos OK (regras publicadas, favorito criado na consola aparece, remover e "Anular" recria o documento
  pela app com as regras novas, persiste ao recarregar, lista/grelha, remover de vez) e 1 adiado (1.º arranque sem
  rede, só no Android, F8). `/code-review medium`: 4 achados; o erro de refresh que escondia a lista foi corrigido
  (com o T4 do `tester` atualizado); gravação rejeitada em silêncio e Firebase em memória sem aviso aceites como
  limitações; `OrientationBuilder` vs regra antiga do `CLAUDE.md` desta branch resolve-se no merge da F8.
- [F7] Testes: 35 do `implementador` (teste primeiro no `SettingsController`; widget tests dos dois ecrãs e da app)
  + 10 do `tester` = 45 novos; suite com 157, todos verdes (`docs/relatorio/testes/F7.md`). Um teste antigo mudou
  com aprovação do utilizador: o da F6 que procurava `UFetchApp(favorites: favorites)` à letra passou a regex, porque
  o `main()` passa também `settings`. Checklist ao vivo no Chrome: 7/7 OK (arranque em PT, ocultar e recarregar,
  tudo oculto, abrir categoria, English e recarregar, lista/grelha, voltar a PT); fechar e reabrir a sério fica para
  o Android (F8). `/code-review medium`: 5 achados menores; 3 corrigidos com testes (falha parcial a ler descartava
  o idioma — o F7-T1 do `tester` foi atualizado ao comportamento novo; abertura falhada do SharedPreferences ficava
  em cache; as definições esperavam pelo Firebase) e 2 para a F8 (rota provisória sem verificar o argumento;
  `OrientationBuilder` vs regra antiga do `CLAUDE.md`).

- [F3] Testes: 15 do `implementador` + 10 do `tester` + 4 da correção do review; suite com 108, todos verdes
  (`docs/relatorio/testes/F3.md`). Checklist ao vivo: 1 pedido real à GNews devolveu 3 notícias portuguesas com título
  e fonte. `/code-review medium`: 6 achados; os 2 importantes (um artigo inválido deitava abaixo a lista; pedido sem
  timeout) corrigidos com testes; 4 menores sem alteração (`catch` genérico do pedido, limite por instância, ficheiros
  gerados fora dos commits, teste do contrato da F2 removido por descrever o stub, a avisar o Leonardo).
- [F4] Testes: 17 do `implementador` + 10 do `tester` + 4 da correção do review; suite com 139 nesta fase, todos
  verdes (`docs/relatorio/testes/F4.md`). Todos de widget com serviço falso, sem API real. Checklist ao vivo: por
  fazer, porque os ecrãs só ficam ligados à app na integração (`main.dart` é do Leonardo). `/code-review medium`: 5
  achados; o importante do overflow da grelha corrigido com testes; o do idioma (a Home e a lista só leem o idioma ao
  carregar) fica para a integração; 3 menores sem alteração (refresh troca a lista por um spinner, só se apanha
  `NewsException`, "Recentes" sem ordenar por data).
- [F5] Testes: 7 do `implementador` + 9 do `tester` + 9 da correção do review; suite com 164, todos verdes
  (`docs/relatorio/testes/F5.md`). Todos de widget, sem API nem plugin reais. Checklist ao vivo: por fazer, porque o
  detalhe só fica ligado à app quando o Integrador registar `Routes.detail`, e o `launchUrl` real só se confirma num
  Android. `/code-review medium`: 5 achados; o importante (esquema do url) corrigido com testes; 4 menores sem
  alteração (`toggle` do favorito sem tratamento de erro, toque duplo abre duas vezes, imagem sem `semanticLabel`,
  marcador "[N chars]" no conteúdo).
- [F9] Testes (parte do João): 51 do `implementador` (32 de tamanhos, 6 de acessibilidade e 13 de robustez) + 9 do
  `tester`; suite com 224, todos verdes (`docs/relatorio/testes/F9.md`). Checklist ao vivo (rodar o ecrã, emulador
  tablet, modo avião): por fazer até à integração no `main.dart`. `/code-review medium`: 5 achados menores, sem
  alteração (atualizações sobrepostas sem `_ticket` na Home e na Categoria, rótulo do cartão com fonte vazia, SnackBar da
  Home dependente do `Scaffold` do shell, pesquisa imediata ao trocar de chip, e `dart format` a misturar
  reformatação com as mudanças).
- [F9] Replaneamento P14 (F9.2 a F9.5): 10 testes novos do `tester` (F9b-T1 a T10) + 2 do `implementador` no detalhe e
  na Pesquisa + 1 do foco; suite com 241, todos verdes (adenda em `docs/relatorio/testes/F9.md`). Checklist ao vivo:
  não feita, fica para a F8 (o emulador arrancou a app, mas o `main.dart` ainda mostra só texto nos separadores).
  `/code-review medium`: 4 achados; o importante (a Pesquisa perdia o foco ao rodar) corrigido com teste; 3 sem
  alteração (detalhe em `Row` em janelas estreitas, grelha estreita na Pesquisa em landscape, puxar na Home a trocar a
  árvore pelo spinner, este já existia).
- [F8] Testes: 7 do `implementador` (percurso integrado) + 3 dos Favoritos → detalhe + 9 do `tester` + 1 da correção
  do review = 20 novos; suite com 338, todos verdes (`docs/relatorio/testes/F8.md`). Dois testes antigos mudaram com
  aprovação do utilizador, porque fixavam o comportamento provisório: o F0 "ecrã vazio" ganhou um `pumpAndSettle` (a
  Home real mostra loading no 1.º frame) e o F6 "tocar no cartão não navega" passou a "abre o detalhe". Checklist ao
  vivo no emulador Android (Medium Phone, Android 17): 9/9 OK (arranque, detalhe e original, favoritos, pesquisa,
  categorias, English, rotação, fechar e reabrir a sério, 1.º arranque sem rede). `/code-review medium`: 3 achados
  menores; a Home passou a seguir também um `NewsService` trocado (corrigido com teste); 2 aceites como limitações.
- [F9] Testes (parte do Leonardo): 54 do `implementador` (5 das Configurações, 4 + 5 de acessibilidade e 40 de
  tamanhos: 4 tamanhos × letra 1.0x/1.5x × 5 casos), 10 do `tester` (F9c-T1 a T10) e 1 da correção do review, num
  total de 65 novos; suite com 403, todos verdes (adenda em `docs/relatorio/testes/F9.md`). Checklist ao vivo na web,
  no browser do painel do Claude a 1024x768, 768x1024, 800x360 e 360x800: OK em tudo o que não depende da GNews
  (Configurações nas duas orientações e em English, Categorias em lista/grelha e painel, Favoritos vazio, Pesquisa
  em landscape/portrait, erro da Home com "Tentar de novo"). Ficaram por ver ao vivo o detalhe a rodar, os Favoritos
  com dados, o modo avião e o TalkBack, porque na web a GNews é bloqueada por CORS e não havia emulador tablet; estão
  cobertos por testes de widget e, no telemóvel, pela checklist da F8 (que também cobriu rodar e sem rede da parte do
  João). `/code-review medium`: 3 achados menores; o nó do cartão dos Favoritos não cobria as margens (corrigido com
  teste); o scroll das Configurações volta ao topo ao rodar (aceite); a data do rótulo usa uma função duplicada (sem
  mudança, o formato é igual ao do `ArticleCard`).

## 9. Execução e entrega
- [Setup] Desenvolvimento com Claude Code: Diretor (plan mode), Orquestrador, subagentes `implementador` e
  `commits`; regras em `CLAUDE.md` e permissões em `.claude/settings.json`.

## 10. Dificuldades encontradas
- [F0] A 1.ª compilação Android demorou ~8 min, porque o Gradle instalou o NDK 28.2, as plataformas 35/36 e o CMake
  3.22.1; para iterar nos ecrãs usa-se o Chrome e o emulador fica para a checklist de cada fase.
- [F2] A F1 e a F2 correram em paralelo na mesma pasta e ambas mexem no `main.dart`: a F2.7 foi feita antes de a F1
  lhe juntar o Firebase, e os commits separam os ficheiros de cada fase.
- [F1] A conta ativa no Firebase CLI não era a dona do projeto: usou-se `flutterfire configure --account=...`, sem
  mudar a conta ativa. No Chrome, cada `flutter run` abre um perfil temporário e cria um utilizador anónimo novo;
  para testar a persistência da sessão usa-se o hot restart (`R`).
- [F6] Sem o ecrã de detalhe na `trilha-b`, o favorito de teste foi criado à mão na consola do Firestore (a 1.ª
  tentativa ficou em `users/teste1` em vez de `users/{uid}/favorites/teste1`). Na web o 1.º arranque sem rede não se
  consegue testar: o SDK JS do Firebase vem da rede, por isso sem ligação o `initializeApp` falha antes do código novo;
  o teste fica para o Android na F8.
- [F7] Na web, cada `flutter run -d chrome` abre um perfil limpo e perde as preferências: o "reabrir a app" testou-se
  recarregando a página. O Chrome oferece-se para traduzir a página, porque o `web/index.html` não declara `lang`;
  não afeta o Android (a `/web` sai do ZIP, D34).

- [F3] Nenhum ecrã usava ainda o serviço, por isso o pedido real fez-se com um teste temporário e a chave lida por
  `--dart-define-from-file`, apagado logo a seguir; a chave nunca foi lida nem escrita.
- [F4] O `main.dart` só regista a rota da Home e mostra placeholders, por isso os ecrãs da F4 só se veem na app depois
  de o Integrador os ligar; até lá a verificação é só por testes de widget.
- [F8] Dois testes antigos descreviam ecrãs provisórios e falharam com a integração; foram alterados só depois de o
  utilizador decidir, não em silêncio. Apagar `ios/ linux/ macos/ windows/` no git deixou ficheiros gerados não
  seguidos nessas pastas, apagados à mão; e um `dart format` ao ficheiro inteiro misturava reformatação com a mudança,
  por isso foi reposto e aplicada só a mudança.
- [F9] Na web, a GNews bloqueia os pedidos por CORS: o header `X-Api-Key` obriga a um pedido preliminar que a GNews
  não aceita, ao contrário do que a D34 assumia. Por isso, a checklist da F9 na web ficou limitada aos ecrãs sem
  notícias, e não havia emulador tablet configurado. O `dart format` ao ficheiro inteiro dos Favoritos voltou a
  misturar reformatação com a mudança; repôs-se o ficheiro e aplicou-se só a mudança, como na F8.

## 11. Limitações e oportunidades de melhoria
- [Setup] A chave da GNews fica dentro do APK (qualquer solução só no cliente fica); um proxy no servidor resolveria,
  mas sai do plano grátis.
- [Setup] Plano grátis da GNews: 100 pedidos por dia, 1 por segundo, notícias com 12 h de atraso.
- [F1] A tratar na F6: se o 1.º arranque for sem rede, o login anónimo não é repetido, e o UID pode ainda ser nulo
  logo após o arranque, por isso o repositório de favoritos deve usar `authStateChanges()`; as regras não validam a
  forma nem o tamanho dos documentos (validar quando os campos do favorito estiverem fechados e restringir a API key
  na Google Cloud Console, já que a config está num repositório público).
- [F6] Pendências da F1 resolvidas: UID por `authStateChanges()` com login repetido; regras a validar forma e
  tamanho; API keys verificadas (já restritas pelo Firebase a 25 APIs; sem restrição por SHA-1 de propósito, porque
  partia a app para quem a compila com outra keystore, p. ex. o professor).
- [F6] Uma escrita rejeitada pelo servidor (p. ex. id demasiado longo de um url enorme) só aparece no log: o favorito
  parece guardado até a app recarregar. Se o Firebase não arrancar, os favoritos ficam só em memória, sem aviso.
- [F7] Ocultar uma categoria só a tira do separador Categorias; a Home (`trilha-a`) ainda não usa as categorias
  visíveis (a ver na F8). Os textos próprios do Material (p. ex. a dica do botão voltar) ficam em inglês, porque a
  app não usa `flutter_localizations` (D23).

- [F3] O limite de 1 pedido/s vale por instância de `NewsService`: a app deve usar só a do `main.dart`. O `catch` do
  pedido mostra "sem internet" para qualquer erro de rede que não seja timeout.
- [F4] A "imagem da app" na Home é o ícone `Icons.newspaper`, porque não há asset (um asset pede alterar o
  `pubspec.yaml`). A Home e a lista por categoria não recarregam sozinhas ao mudar o idioma, e atualizar por puxar
  esconde a lista com um spinner.
- [F5] O detalhe usa o favorito em memória até à F6; quando a F6 gravar no Firestore, o `toggle` precisa de tratar
  falhas de rede. A imagem não tem descrição para leitores de ecrã (fica para a F9) e o conteúdo mostra o marcador de
  corte da GNews tal como vem.
- [F9] A acessibilidade só foi verificada pela árvore de `Semantics` nos testes, sem TalkBack real; os tamanhos só em
  testes de widget, sem emulador de tablet. A parte do Leonardo (ecrãs da F6 e F7) e a integração ainda não estão
  cobertas.
- [F9] Com `OrientationBuilder`, um tablet em portrait fica em lista de 1 coluna e o detalhe em coluna (efeito aceite);
  em ecrã dividido, uma janela estreita em landscape usa `Row` no detalhe e a grelha pode ficar com cartões de ~215 px.
  Ao vivo só se confirmaram o arranque no emulador Android e o separador "Início" do shell; os ecrãs ainda não estão
  ligados ao `main.dart`.
- [F8] Mudar o idioma recria a Home: sem rede, a lista que estava visível dá lugar ao erro (em vez de ficar com um
  aviso) e perde-se o scroll; cada mudança gasta um pedido à GNews (100 por dia), mesmo a alternar várias vezes.
  A Home ainda não usa as categorias visíveis (pendência da F7).
- [F9] Parte do Leonardo: rodar as Configurações volta o scroll ao topo, porque portrait e landscape usam árvores
  diferentes (aceite: o ecrã é curto). Na web as notícias não carregam (CORS da GNews com o header `X-Api-Key`); só o
  Android é avaliado (D75). A acessibilidade dos Favoritos e das Categorias só foi verificada pela árvore de
  `Semantics` nos testes, sem TalkBack real.

## 12. Conclusão

## Figuras a capturar

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Gaveta de apps do Android com o ícone "U-Fetch" | F0 | sim |
| 2 | Navegação base: separadores Início e Categorias, em PT | F2 | sim |
| 3 | Consola Firebase: utilizador anónimo em Authentication → Users | F1 | sim |
| 4 | Laboratório de testes de regras: dono permitido e outro UID negado | F1 | sim |
| 5 | Home com destaques e recentes, em portrait | F4 | sim |
| 6 | Lista de notícias em grelha num tablet (landscape) | F4 | sim |
| 7 | Pesquisa com resultados e filtro PT/EN | F4 | sim |
| 8 | Detalhe da notícia com imagem, fonte, data e botão "Abrir notícia original" | F5 | sim |
| 9 | Detalhe em landscape com a imagem ao lado do texto | F9 | sim |
| 10 | Pesquisa em landscape com o campo ao lado dos resultados | F9 | sim |
| 11 | Favoritos com um favorito: lista (portrait) e grelha (landscape) | F6 | sim |
| 12 | Consola Firestore: `users/{uid}/favorites/{id}` com `savedAt` | F6 | sim |
| 13 | Categorias: lista (portrait), grelha (landscape) e painel "Mostrar/ocultar" | F7 | sim |
| 14 | Configurações em PT e em EN (barra e títulos traduzidos) | F7 | sim |
| 15 | Percurso no Android: Home → detalhe com o coração → separador Favoritos | F8 | sim |
| 16 | Home e barra em inglês depois de mudar o idioma nas Configurações | F8 | sim |
| 17 | Configurações em landscape: Idioma e Sobre lado a lado (tablet ou telemóvel) | F9 | sim |

## Tabelas a preencher

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Requisitos RF1–RF8 e RT1–RT5 → onde estão implementados | F10 | sim (`tabelas.md`) |
| 2 | Lista de siglas e acrónimos | F10 | sim (`tabelas.md`) |
| 3 | Testes por fase (de docs/relatorio/testes/) | F10 | sim (`tabelas.md`) |

### Correção GNews no Chrome (12/12/2026)
O bloqueio CORS referido na F9 foi identificado no preflight OPTIONS causado por X-Api-Key. D79 substitui o header pelo parâmetro apikey e, por pedido do utilizador, fixa a chave no serviço, mantendo a injeção para testes. Os comandos dart-define deixam de ser necessários para a GNews. Validado: flutter analyze sem problemas; 403 testes passaram; notícias carregadas no Chrome em localhost. Uma imagem externa não carregou, com placeholder apresentado.

### Chave da GNews fora do código (D80, 12/12/2026)
A D79 pôs a chave em `lib/services/news_service.dart`, mas o enunciado diz que a chave não deve estar no código-fonte público, e o repositório é público. A D80 volta a ler a chave com `--dart-define-from-file` e mantém o `apikey` no URL; a chave publicada fica no histórico e tem de ser trocada em gnews.io. Validado: flutter analyze sem problemas; 403 testes passaram.
