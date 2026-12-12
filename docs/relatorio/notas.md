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
- [F7] `SettingsController` com armazenamento injetado (`SettingsStorage`: em memória nos testes, shared_preferences
  na app), como o `FavoritesRepository`; muda em memória e notifica antes de gravar, para a interface mudar logo. O
  `main()` lê as definições em paralelo com o arranque do Firebase e espera por elas antes do `runApp`, para o 1.º
  ecrã já sair no idioma guardado sem depender do Firebase.

## 4. API de notícias
- [Setup] GNews v4 escolhida em vez da NewsAPI: pt e en, 9 categorias, `id` próprio, pesquisa (D17).
- [Setup] A GNews não devolve autor: mostra-se a fonte (`source.name`).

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
- [F6] Favoritos (RF5): lista em portrait e grelha em landscape (`OrientationBuilder`, D76), puxar para atualizar
  também no vazio e no erro (D78), remover com "Anular"; com a lista carregada, um refresh falhado só avisa (SnackBar)
  em vez de a esconder. Sem imagens (só texto guardado); abrir o detalhe a partir dos favoritos fica para a F8.
- [F7] Categorias (RF2): só as visíveis, lista em portrait e grelha em landscape (D76); tocar abre
  `Routes.categoryNews` com a categoria (ecrã provisório até à F8, onde entra o `CategoryNewsScreen` do João);
  "Mostrar/ocultar" abre um painel com um interruptor por categoria; com todas ocultas, mensagem e botão.
  Configurações (RF7): Português/English com `RadioGroup` (a app inteira muda logo), nomes das línguas na própria
  língua, títulos de secção como cabeçalho para leitores de ecrã, secção "Sobre"; conteúdo centrado com largura
  máxima, para não esticar no tablet.

## 7. Interface (línguas, portrait/landscape/tablet, acessibilidade)
- [F2] Idioma: a variável `appLanguage` é a fonte única do `tr` e só o `SettingsController` a muda; um
  `ListenableBuilder` à volta do `MaterialApp` traduz a app inteira quando o idioma muda.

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

## 12. Conclusão

## Figuras a capturar

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Gaveta de apps do Android com o ícone "U-Fetch" | F0 | |
| 2 | Navegação base: separadores Início e Categorias, em PT | F2 | |
| 3 | Consola Firebase: utilizador anónimo em Authentication → Users | F1 | |
| 4 | Laboratório de testes de regras: dono permitido e outro UID negado | F1 | |
| 5 | Favoritos com um favorito: lista (portrait) e grelha (landscape) | F6 | |
| 6 | Consola Firestore: `users/{uid}/favorites/{id}` com `savedAt` | F6 | |
| 7 | Categorias: lista (portrait), grelha (landscape) e painel "Mostrar/ocultar" | F7 | |
| 8 | Configurações em PT e em EN (barra e títulos traduzidos) | F7 | |

## Tabelas a preencher

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Requisitos RF1–RF8 e RT1–RT5 → onde estão implementados | F10 | |
| 2 | Lista de siglas e acrónimos | F10 | |
| 3 | Testes por fase (de docs/relatorio/testes/) | F10 | |
