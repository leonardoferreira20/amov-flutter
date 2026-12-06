---
name: checkpoint
description: Fecha uma fase do U-Fetch — analyze e test, testes extra do tester, /code-review, checklist ao vivo, notas do relatório, quadro, lista de commits para aprovar, agente commits e push só com "sim".
argument-hint: "[F0..F10]"
disable-model-invocation: true
---

# /checkpoint $ARGUMENTS

Pára sempre que o utilizador tiver de decidir. Nunca faz push sem "sim" explícito de quem usa a sessão.

1. `flutter analyze` sem erros e `flutter test` verde; se falhar, pára e mostra.
2. Testes extra: delega ao agente `tester` ("Fase $ARGUMENTS: confirma com 5–10 testes novos e escreve o relatório
   em docs/relatorio/testes/$ARGUMENTS.md"). Mostra o resumo. Para cada anomalia o utilizador decide: erro do código
   → `implementador` (1 tentativa + 1 correção) e repetem-se os passos 1 e 2 só para os testes que falharam; teste
   errado → o `tester` corrige e regista no relatório.
3. Revisão: corre `/code-review medium` sobre as alterações (só relata; sem `--fix`). Mostra os achados; o utilizador
   decide o que corrigir. Cada correção volta ao `implementador` e repete-se o passo 1.
4. Checklist ao vivo: 5–8 passos numerados para o humano verificar na app (abrir ecrãs da fase, rodar o ecrã, tablet,
   modo avião, mudar idioma, fechar e reabrir, conforme a fase). Pergunta se lanças tu a app no Android Studio ou se
   eu corro `flutter run --dart-define-from-file=config/api_keys.json` (só com autorização). Espera OK ou falha por passo.
5. Relatório: acrescenta 3–5 linhas em `docs/relatorio/notas.md`, no capítulo certo (decisões e porquê, dificuldades,
   limitações), e as capturas a fazer em "Figuras a capturar". Acrescenta ainda uma linha no capítulo 8: testes da
   fase (do relatório do tester), resultado da checklist ao vivo (passos OK ou falhados) e achados do `/code-review`
   com a decisão tomada. Mostra o texto ao utilizador.
6. Quadro: atualiza só a linha da fase em `docs/orquestracao/QUADRO.md` (estado "feita" e notas curtas).
7. Commits: propõe a lista (um commit por tema; ficheiros e mensagem de cada um segundo
   `docs/orquestracao/COMMITS.md`; os testes novos num commit `test`; as notas, o quadro e o relatório de testes num
   commit `docs`). Espera aprovação ou alterações.
8. Com a lista aprovada, delega ao agente `commits` (a lista é a mensagem). Mostra o `git log --oneline` que ele devolver.
9. Pergunta: "Faço push de <branch> para origin?". Só com "sim" explícito corre `git push` (o terminal volta a pedir
   autorização).
