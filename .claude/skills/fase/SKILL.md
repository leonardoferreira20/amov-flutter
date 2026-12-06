---
name: fase
description: Começa ou retoma uma fase do U-Fetch (F0–F10) — rotina antes de começar, cartão da fase, confirmação com o utilizador e delegação ao implementador, uma tarefa de cada vez.
argument-hint: "[F0..F10]"
disable-model-invocation: true
---

# /fase $ARGUMENTS

1. Antes de começar: `git status`; se não estiver limpo, pára e mostra o que há. Confirma em
   `docs/orquestracao/QUADRO.md` a branch da fase; se não for a atual, pergunta antes de `git switch`. Depois `git pull`.
2. Lê o cartão $ARGUMENTS em `docs/orquestracao/FASES.md` e a linha da fase no `QUADRO.md`. Se uma fase de que esta
   depende não estiver feita, pára e diz.
3. Mostra ao utilizador o objetivo, o "feito quando" e as tarefas numeradas (uma tarefa = uma mudança pequena com
   teste). Espera confirmação ou alterações. Mudança de requisitos ou de abordagem → plan mode (Diretor).
4. Marca a fase "em curso" no `QUADRO.md` (só a linha desta fase).
5. Para cada tarefa, uma de cada vez: delega ao agente `implementador` com a mensagem abaixo, preenchida. Mostra ao
   utilizador o resumo da entrega (ficheiros, analyze, test, dúvidas). Se o implementador parou numa decisão
   reservada ou falhou 2 vezes, pergunta ao utilizador antes de continuar.
6. Só passa à tarefa seguinte com `flutter analyze` sem erros e `flutter test` verde.
7. Guarda as linhas "Decisão e porquê" de cada entrega para o `/checkpoint`.
8. Com todas as tarefas feitas, diz ao utilizador que a fase está pronta para `/checkpoint $ARGUMENTS`.

## Mensagem de delegação (preencher e enviar ao `implementador`)

Tarefa <Fn.k>: <objetivo numa frase>.
Feito quando: <critério observável>.
Ficheiros a criar ou alterar: <lista exata>. Não toques noutros.
Testes: <teste a escrever primeiro, ou widget test a seguir ao ecrã>; no fim `flutter analyze` e `flutter test`.
Contexto: <contratos, classes ou ficheiros a ler; decisões aplicáveis de docs/orquestracao/DECISOES.md>.
Proibido: commits, push, editar CLAUDE.md ou .claude/, ler config/api_keys.json, flutter run, emulador, adb, flutter pub add.
Preserva o trabalho de outras pessoas e o código fora da tarefa.
Pára e devolve se: decisão reservada (CLAUDE.md, ponto 3), ficheiro partilhado ou de outra pessoa, ou 2.ª falha
(1 tentativa + 1 correção).
Entrega: ficheiros alterados, resultado de analyze e test, dúvidas e 1–2 linhas "decisão e porquê".
