# Decisões do U-Fetch (decisão — porquê)

Registo das decisões confirmadas pelos dois. Serve o capítulo 2 do relatório. Decisões novas: acrescentar no fim,
com número seguinte, depois de confirmadas no plan mode.

## Âmbito, requisitos e app
- **D1** Orquestração mínima (núcleo em ~meio dia; o resto só como extra) — prazo de entrega 13/12/2026.
- **D2** Favoritos no Cloud Firestore, plano Spark; sem Cloud Storage — grátis e sem cartão; o Storage exige o plano
  Blaze desde 03/02/2026.
- **D3** Idioma e definições no ecrã Configurações, guardados com shared_preferences — dados locais e simples.
- **D4** Sem registo nem login; um UID interno separa os favoritos de cada utilizador — o enunciado não exige contas.
- **D5** Slides AMovP13 e Flutter_Dart como apoio; estrutura `lib/{models,screens,services,utils,widgets}` —
  referência das aulas (AMovP13, slide 14).
- **D6** Desenvolver em `U_Fetch` (`pt.isec.amov.u_fetch`), com código parecido com o das aulas — coerência com o
  que foi ensinado.
- **D7** Sem repositório remoto no início; criação definida no setup — o remoto ficou decidido em D38.
- **D17** API de notícias = GNews v4 — tem pt e en, 9 categorias, `id` próprio e pesquisa; a NewsAPI grátis só dá
  manchetes por categoria dos EUA e só em desenvolvimento.
- **D18** Chave GNews em `config/api_keys.json` (fora do git), lida com `--dart-define-from-file` e
  `String.fromEnvironment`; no ZIP vai a chave de um de nós — o enunciado proíbe a chave no código público; sem pacotes.
- **D19** UID = autenticação anónima do Firebase; regras com `request.auth.uid == userId` — as regras conseguem
  verificar o dono; um UUID local deixaria a base aberta.
- **D20** Categorias = lista local + mostrar/ocultar em shared_preferences; cada categoria → categoria GNews ou termo
  de pesquisa — a GNews não tem Política nem Cultura.
- **D21** Navegação = BottomNavigationBar + `Navigator.pushNamed` — o enunciado nomeia os dois.
- **D22** Estado = `setState` + `ChangeNotifier`/`ListenableBuilder`, sem pacotes — só APIs do Flutter, como nas aulas.
- **D23** Manter `material_ui`; textos PT/EN sem gen-l10n — poucos textos; evita `ambiguous_import` com
  `flutter_localizations`.
- **D24** 1.º arranque sempre em PT; depois vale a escolha guardada — simplicidade; desvio consciente ao enunciado
  (idioma do dispositivo), explicado no relatório. Reconfirmada a 12/12, depois de comparar com a aula P14.
- **D30** Todo o Android (telemóveis e tablets, portrait e landscape) com layout adaptável — requisito técnico;
  `lib/` neutro de plataforma (emendada por D76).
- **D34** Web só no PC, para testes (Chrome em localhost); sem `dart:io`; `/web` apagada na entrega — testes rápidos;
  a GNews grátis só aceita CORS de localhost.

## Equipa, fases e git
- **D27** Integrador = Leonardo (F0, F1, F2, F8); único a alterar `main.dart`, `pubspec.yaml`, rotas, modelos e i18n —
  evita conflitos nos ficheiros partilhados.
- **D28** Trilha A (F3–F5) = João; Trilha B (F6–F7) = Leonardo — trabalho em paralelo sobre contratos comuns.
- **D29** O Leonardo também usa Claude Code → orquestração guardada no repositório — mesmas regras para os dois.
- **D31** Carga: Leonardo F0–F2 e F6–F8; João F3–F5; F9 e F10 partilhadas — divisão aceite pelos dois.
- **D35** Branches `main`, `trilha-a` e `trilha-b`; merges só no fim da F2 e na F8; sem worktrees — cada um tem o seu
  clone; integração controlada.
- **D36** Commits só pelo agente `commits`, com lista aprovada no checkpoint; push pede sempre — controlo sem um
  clique por commit.
- **D37** No repositório: `firebase_options.dart`, `CLAUDE.md`, `.claude/` (settings, agents, skills) e `docs/`;
  locais: `CLAUDE.local.md`, `.claude/settings.local.json` e plugins — a documentação do Firebase permite as chaves
  Firebase no código; preferências pessoais ficam fora.
- **D38** Remoto GitHub público `leonardoferreira20/amov-flutter`; `.gitignore` com a chave desde o 1.º commit;
  regras do Firestore corretas desde a F1 — um repositório público obriga a cuidado com segredos.
- **D39** Uma chave GNews por pessoa, fora do git — 100 pedidos por dia por chave.
- **D40** 1.º push pelo João (projeto + orquestração); o Leonardo clona e começa a F0 — a orquestração foi montada
  neste PC.
- **D41** Quadro e mapa de donos em `QUADRO.md`; um agente de cada vez em comandos flutter, emulador e Chrome;
  "antes de começar" = status → branch → pull — evita conflitos e disputa de recursos.

## Testes e relatório
- **D25** Relatório incremental: notas no fim de cada fase — não perder decisões e dificuldades (emendada por D64).
- **D26** Relatório final feito com a skill docx na app desktop (emendada por D65).
- **D32** Teste primeiro só na lógica; widget test após cada ecrã; dependências injetadas; nunca ajustar testes em
  silêncio — TDD onde rende mais, sem atrasar.
- **D33** Sem testes de integração automáticos; checklist ao vivo por fase — os testes de integração pedem
  dispositivo e tempo.
- **D55** Os 3 PDFs de `docs/` vão para o git — escolha consciente, com o repositório público.
- **D63** Relatório no modelo ISEC/DEIS do relatório anterior, com 12 capítulos — cobre a secção IV do enunciado.
- **D64** `docs/relatorio/notas.md` organizado por capítulo, com figuras e tabelas a preencher — facilita o relatório
  final (emenda D25).
- **D65** Relatório final = cópia do .docx anterior editada com a skill docx; PDF exportado no Word — mantém capa,
  estilos e índices (emenda D26).
- **D66** O relatório anterior (.docx) vai para o git — escolha consciente, com o repositório público.

## Ferramentas e orquestração
- **D8** Sem o plugin oficial dart-flutter (MCP + skills); usar `flutter analyze` e `flutter test` — menos peças e
  tokens; o MCP é experimental.
- **D9** Instalar o plugin Ponytail — regras de "bem feito, não complicado" em todas as sessões.
- **D10** Graphify só como extra — projeto pequeno; suporte a Dart não verificado.
- **D11** Cortados Nomik, RAG do GPS e outros MCP — sem Dart ou sem necessidade num projeto pequeno.
- **D12** Instalar o Superpowers, com falhas críticas e mudanças de abordagem perguntadas ao utilizador — boas
  práticas (verificar, depurar pela causa) sem perder o controlo.
- **D13** Guarda = regras no CLAUDE.md + permissões `ask`; hook só se falharem — simples; o Superpowers dá
  precedência ao CLAUDE.md.
- **D14** Decisões reservadas ao utilizador: push, merge, apagar trabalho, requisitos e abordagem, falhas críticas —
  HITL onde conta.
- **D15** Dependências não são decisão reservada; `flutter pub add` pede autorização como qualquer comando — evita
  paragens a mais.
- **D16** Alterar trabalho feito: livre se o impacto for local e os testes passarem; perguntar se é partilhado, se
  parte testes, se apaga código ou se falha um requisito — equilíbrio entre autonomia e segurança.
- **D42** `allow` só para leitura e verificação: `flutter analyze`, `flutter test`, `git status`, `git diff`,
  `git log` — menos cliques sem risco.
- **D43** `deny` de `Read` e `Edit` em `config/api_keys.json` — o agente nunca precisa de ver a chave.
- **D44** `ask` em Edit de `CLAUDE.md` e `.claude/**` e em git push/merge/rebase/reset/branch -D/worktree,
  `flutter run`, emulador e `adb` (Bash e PowerShell) — as ações reservadas pedem sempre.
- **D45** `docs/SETUP.md` com os passos de setup do projeto — os dois montam o ambiente da mesma forma.
- **D46** Ponytail em modo `full`, com o mapa desligado (`PONYTAIL_MAP=0`) — o mapa não lê `.dart`; poupa tokens.
- **D47** Aceitar a statusline do Ponytail — escolha pessoal, fora do repositório.
- **D48** Plugins instalados com `--scope local` — cada PC instala os seus; nada de plugins no git.
- **D49** Revisor = `/code-review` no checkpoint, só a relatar — já vem com o Claude Code.
- **D50** `allow` de `git add` e `git commit` + regra "só o agente commits faz commits" — commits sem prompt; o push
  continua a pedir.
- **D51** Diretor em Opus 5.5; Orquestrador em Sonnet 5.5 — planear pede mais raciocínio do que seguir o plano.
- **D52** Diretor = plan mode com `opusplan` — sem ficheiro extra; troca de modelo automática.
- **D53** Subagentes: `implementador` (Sonnet, medium), uma tarefa de cada vez, e `commits` (Haiku, low) — código com
  Sonnet; tarefa mecânica com Haiku.
- **D54** Modelo e esforço fixados em `.claude/settings.json` (Opus high, Sonnet medium) — igual nos dois PCs.
- **D56** Padrão de commits em ficheiro, sem Co-Authored-By; `attribution.commit` vazio — histórico limpo e uniforme.
- **D57** CLAUDE.md curto, em 9 pontos — regras sempre carregadas com poucos tokens.
- **D58** Skills `fase` e `checkpoint`, agentes `implementador` e `commits` e a estrutura de `docs/` — o mesmo fluxo
  em todas as fases.
- **D59** Commits `tipo(âmbito): resumo` + O quê / Porquê / Validação — mensagens úteis para o relatório e a defesa.
- **D60** Mapeamento do pacote GPS fechado; `verificar-commit.py` cortado — o pacote era para outro projeto e outra
  escala.
- **D61** Mensagem de delegação fixa na skill `fase` — o subagente começa sem contexto; a mensagem tem de bastar.
- **D62** `implementador` com 1 tentativa + 1 correção — evita ciclos longos; a 2.ª falha volta ao utilizador.
- **D67** `ask` em `git commit --amend` (Bash e PowerShell) — o `allow` de `git commit *` deixava passar o `--amend`,
  que o CLAUDE.md proíbe.
- **D68** `PowerShell` nas ferramentas dos dois agentes — no Windows sem Git Bash o Claude Code usa PowerShell.
- **D69** Skills `fase` e `checkpoint` só por comando (`disable-model-invocation: true`); no checkpoint o quadro é
  atualizado antes dos commits — HITL, e o quadro entra no commit da fase.
- **D70** Fluxo de testes reconfirmado: o mesmo `implementador` escreve o teste e o código; sem testador separado —
  prazo e tokens; mitigado pela regra dos testes e pelo `/code-review`.
- **D71** Esforço do plan mode à mão: ao planear, `/effort` → `high` → `s` (só nesta sessão); o `settings.json` não
  muda — verificado que o `modelSettings` do Opus não chega à sessão `opusplan` (fica `medium` também em plan mode)
  e a documentação não prevê esforço próprio para o plan mode; um `effortLevel` global subiria também o Sonnet
  (emenda D54).
- **D72** Agente `tester` (Sonnet, medium) no `/checkpoint`: 5–10 testes novos por fase, a partir do cartão e dos
  requisitos, só em `test/`; anomalias decididas pelo utilizador — confirmação independente sem mudar o TDD da fase
  (complementa D70).
- **D73** Relatório de testes por fase em `docs/relatorio/testes/Fn.md`, segundo `RELATORIO-TESTES.md` (ISO/IEC/IEEE
  29119-3 "Test Completion" + secções do "Test Summary Report"); resumo de testes, checklist e revisão no capítulo 8
  das notas — base do capítulo 8 do relatório e da defesa.
- **D74** Hook `PreToolUse` só no agente `tester` (frontmatter), em Node e na forma exec, que bloqueia escritas fora
  de `test/` e `docs/relatorio/testes/`; se o hook falhar, a escrita não avança — a regra "nunca mexe em `lib/`" deixa
  de ser só texto; hooks globais de proteção de testes e de fase TDD recusados por partirem o fluxo D70/D32 (emenda D13).

## Alinhamento com a aula P14 (projeto Metgeo, 12/12)
- **D75** Só `android/` e `web/` no repositório; `ios/`, `linux/`, `macos/` e `windows/` apagadas na F9; `/web` fica
  para testes e só sai no ZIP (D34) — igual ao projeto da aula; só a componente Android é avaliada.
- **D76** Rotação com `OrientationBuilder` (P14, diapositivo 10): portrait → `Column`/lista, landscape → `Row`/grelha;
  a largura só decide o n.º de colunas da grelha — é o que o professor ensinou (emenda D30 e a regra
  "`LayoutBuilder` / `MediaQuery.sizeOf`").
- **D77** Sem o banner DEBUG (`debugShowCheckedModeBanner: false` no `MaterialApp`); os `debugPrint` ficam — P14,
  diapositivo 6; as mensagens só aparecem na consola em debug.
- **D78** Puxar para atualizar (`RefreshIndicator`) em todas as listas de notícias, também nos estados vazio e erro;
  o botão Atualizar da Categoria fica — na web o rato não puxa.

- **D79** 12/12/2026, pedido explícito do utilizador: chave GNews diretamente no valor por omissão de lib/services/news_service.dart; mantém-se a injeção para testes. Autenticação por parâmetro pikey em vez de X-Api-Key: o preflight OPTIONS não devolve cabeçalhos CORS, mas o GET simples devolve. Substitui D18 e a orientação anterior de autenticação em CLAUDE.md. A chave passa a estar no código acompanhado pelo Git; não foi feito commit.
- **D80** 12/12/2026, decisão do Leonardo: a chave sai do código e volta a ser lida com `--dart-define-from-file` (`String.fromEnvironment('GNEWS_API_KEY')`), porque o enunciado (II, API REST) diz que a chave não deve estar no código-fonte público e o repositório é público. Mantém-se da D79 o parâmetro `apikey` no URL (resolve o CORS). A chave publicada pela D79 fica no histórico do Git, por isso tem de ser substituída por uma nova em gnews.io.
