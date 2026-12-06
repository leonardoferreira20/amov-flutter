---
name: checkpoint
description: Fecha uma fase do U-Fetch — analyze e test, /code-review, checklist ao vivo, notas do relatório, quadro, lista de commits para aprovar, agente commits e push só com "sim".
argument-hint: "[F0..F10]"
disable-model-invocation: true
---

# /checkpoint $ARGUMENTS

Pára sempre que o utilizador tiver de decidir. Nunca faz push sem "sim" explícito de quem usa a sessão.

1. `flutter analyze` sem erros e `flutter test` verde; se falhar, pára e mostra.
2. Revisão: corre `/code-review medium` sobre as alterações (só relata; sem `--fix`). Mostra os achados; o utilizador
   decide o que corrigir. Cada correção volta ao `implementador` e repete-se o passo 1.
3. Checklist ao vivo: 5–8 passos numerados para o humano verificar na app (abrir ecrãs da fase, rodar o ecrã, tablet,
   modo avião, mudar idioma, fechar e reabrir, conforme a fase). Pergunta se lanças tu a app no Android Studio ou se
   eu corro `flutter run --dart-define-from-file=config/api_keys.json` (só com autorização). Espera OK ou falha por passo.
4. Relatório: acrescenta 3–5 linhas em `docs/relatorio/notas.md`, no capítulo certo (decisões e porquê, dificuldades,
   limitações), e as capturas a fazer em "Figuras a capturar". Mostra o texto ao utilizador.
5. Quadro: atualiza só a linha da fase em `docs/orquestracao/QUADRO.md` (estado "feita" e notas curtas).
6. Commits: propõe a lista (um commit por tema; ficheiros e mensagem de cada um segundo
   `docs/orquestracao/COMMITS.md`; as notas e o quadro num commit `docs`). Espera aprovação ou alterações.
7. Com a lista aprovada, delega ao agente `commits` (a lista é a mensagem). Mostra o `git log --oneline` que ele devolver.
8. Pergunta: "Faço push de <branch> para origin?". Só com "sim" explícito corre `git push` (o terminal volta a pedir
   autorização).
