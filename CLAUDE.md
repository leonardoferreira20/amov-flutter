# U-Fetch — instruções para o Claude Code

## 1. Projeto
- App Flutter de notícias "U-Fetch" (Arquiteturas Móveis, ISEC 2026/27), feita pelo João e pelo Leonardo.
- Alvo: Android (telemóveis e tablets, portrait e landscape). Web só para testes no PC (Chrome em localhost).
  Pastas de plataforma: só `android/` e `web/`; não correr `flutter create .` (recria as outras).
- Entrega: 13/12/2026. Enunciado: `docs/AMov.ProjetoFlutter_PT.pdf`. Responder sempre em português de Portugal.
- Plano e estado em `docs/orquestracao/`: `FASES.md` (cartões F0–F10), `QUADRO.md` (estado e donos),
  `DECISOES.md` (decisões e porquê), `COMMITS.md` (padrão de commits). Notas do relatório: `docs/relatorio/notas.md`.
  Setup: `docs/SETUP.md`.

## 2. Papéis
- Diretor = plan mode (modelo `opusplan` → Opus): discute, planeia e replaneia; o utilizador aprova o plano.
- Orquestrador = a sessão fora do plan mode (Sonnet): `/fase Fn` delega ao agente `implementador`, uma tarefa de cada vez.
- `implementador`: faz uma tarefa, corre `flutter analyze` e `flutter test`, devolve resumo. Nunca faz commits.
- `tester`: no `/checkpoint`, escreve 5–10 testes novos só em `test/` e o relatório
  `docs/relatorio/testes/Fn.md`. Nunca mexe em `lib/`.
- `commits`: só no `/checkpoint`, com a lista de commits aprovada pelo utilizador.
- Revisor: `/code-review` no `/checkpoint` (só relata; sem `--fix`).

## 3. Decisões reservadas ao utilizador (parar e perguntar)
- Push, merge, rebase, reset, apagar branches ou trabalho.
- Requisitos e abordagem: interpretação do enunciado, arquitetura, navegação, estado, estrutura de pastas.
- Falha não resolvida: 1 tentativa + 1 correção; à 2.ª falha parar e devolver ao utilizador.
- Alterar trabalho já feito é livre se o impacto for local (um botão, um bug, um ecrã) e os testes passarem;
  dizer no fim o que mudou e porquê. Parar e perguntar se:
  (a) mexe em algo partilhado: modelos, serviços, rotas, tema, i18n, `main.dart`, `pubspec.yaml`
      (só o Integrador, Leonardo, altera estes, um de cada vez);
  (b) faz falhar testes de outras features;
  (c) apaga funcionalidade ou código significativo;
  (d) deixa de cumprir um requisito do enunciado.
- Nunca ajustar testes em silêncio para aceitar a implementação.
- Ficheiro de outra pessoa (mapa de donos em `QUADRO.md`) → parar e avisar.
- Dependências novas podem ser propostas; `flutter pub add` só com autorização.

## 4. Git
- Branches: `main` (só integrado), `trilha-a` (João: F3–F5), `trilha-b` (Leonardo: F6–F7).
  F0–F2 no `main` pelo Leonardo. Merges só no fim da F2 e na F8, com aprovação.
- Antes de começar: `git status` limpo → `git switch <branch>` → `git pull`.
- Só o agente `commits` faz `git add` e `git commit`, seguindo `docs/orquestracao/COMMITS.md`; sem linhas Co-Authored-By.
- Push só com "sim" explícito de quem usa a sessão, de cada vez. Nunca `--force` nem `--amend`. Sem worktrees.
- Nunca ler, editar nem commitar `config/api_keys.json`.

## 5. Código
- Pastas: `lib/models`, `lib/screens`, `lib/services`, `lib/utils`, `lib/widgets`. Ficheiros em snake_case.
- Importar `package:material_ui/material_ui.dart`; nunca `package:flutter/material.dart` nem `flutter_localizations`.
- Navegação: `BottomNavigationBar` (Home, Categorias, Favoritos, Configurações) + `Navigator.pushNamed`; sem go_router.
- Estado: `setState` em cada ecrã + `ChangeNotifier`/`ListenableBuilder` para estado partilhado
  (idioma, favoritos, categorias); sem pacotes de estado.
- Textos PT/EN com `tr(pt, en)`; 1.º arranque sempre em PT (desvio consciente ao enunciado, vai no relatório);
  idioma e categorias visíveis guardados em shared_preferences.
- Sem `dart:io` em `lib/` (a app também corre na web para testes).
- Rotação com `OrientationBuilder` (aula P14): portrait → `Column`/lista, landscape → `Row`/grelha; portrait,
  landscape e tablet sem perder funções. Listas com puxar para atualizar (`RefreshIndicator`), também vazias ou com erro.
- Padrões das aulas: `StatefulWidget` + `setState`; `MaterialApp(routes: {...})` com
  `debugShowCheckedModeBanner: false`; `Navigator.pushNamed<T>(context, rota, arguments: ...)` +
  `Navigator.pop(context, valor)`; `colorScheme: .fromSeed(seedColor: ...)`.

## 6. GNews e Firebase
- GNews v4: chave no header `X-Api-Key`, lida só com `const String.fromEnvironment('GNEWS_API_KEY')`;
  sem chave → mensagem de erro clara.
- Limites grátis: 1 pedido/s e 100/dia → a Home faz um só pedido; os testes nunca chamam a API real.
- A GNews não tem `author` → mostrar `source.name`.
- Firebase: Auth anónima (`signInAnonymously()` no arranque); favoritos no Firestore em
  `users/{uid}/favorites/{id}`, com dados suficientes para os mostrar sem a API; regras `request.auth.uid == userId`.

## 7. Testes
- Teste primeiro só na lógica: `lib/models`, `lib/services` e controllers.
- Widget test logo após cada ecrã (com dados, vazio, erro).
- Dependências injetadas: `http.Client` (`MockClient` de `package:http/testing.dart`) e armazenamento em memória;
  sem pacotes de mocks.
- Sem testes de integração automáticos; no fim de cada fase o humano faz uma checklist ao vivo.
- No `/checkpoint`, o `tester` acrescenta 5–10 testes por fase e escreve o relatório segundo
  `docs/orquestracao/RELATORIO-TESTES.md`.

## 8. Superpowers e Ponytail
- Estas instruções têm precedência sobre as skills dos plugins.
- Planos e specs vão para `docs/orquestracao/FASES.md`, não para `docs/superpowers/`.
- Sem worktrees. Um agente de cada vez em comandos `flutter`, emulador, telemóvel e Chrome; sem subagentes em paralelo.
- TDD só no âmbito do ponto 7; apagar código só depois de perguntar.
- Commits só pelo agente `commits`.

## 9. Comandos
- Livres: `flutter analyze`, `flutter test`.
- Só com autorização: `flutter run --dart-define-from-file=config/api_keys.json` (Android) ou com `-d chrome`;
  abrir o emulador ou ligar o telemóvel.
- Início de fase: `/fase Fn`. Fim de fase: `/checkpoint`.
