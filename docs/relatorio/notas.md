# Notas do relatório (por capítulo)

No fim de cada fase o `/checkpoint` acrescenta 3–5 linhas no capítulo certo: decisões e porquê, dificuldades,
limitações. Formato de cada nota: `- [Fn] texto`. O relatório final é uma cópia do relatório anterior (.docx) com
este conteúdo (D65). Decisões completas: `docs/orquestracao/DECISOES.md`.

## 1. Introdução

## 2. Requisitos e decisões
- [Setup] Desvio consciente: o 1.º arranque é sempre em PT, em vez do idioma do dispositivo (D24).

## 3. Arquitetura e organização

## 4. API de notícias
- [Setup] GNews v4 escolhida em vez da NewsAPI: pt e en, 9 categorias, `id` próprio, pesquisa (D17).
- [Setup] A GNews não devolve autor: mostra-se a fonte (`source.name`).

## 5. Firebase e persistência

## 6. Funcionalidades

## 7. Interface (línguas, portrait/landscape/tablet, acessibilidade)

## 8. Testes

## 9. Execução e entrega
- [Setup] Desenvolvimento com Claude Code: Diretor (plan mode), Orquestrador, subagentes `implementador` e
  `commits`; regras em `CLAUDE.md` e permissões em `.claude/settings.json`.

## 10. Dificuldades encontradas

## 11. Limitações e oportunidades de melhoria
- [Setup] A chave da GNews fica dentro do APK (qualquer solução só no cliente fica); um proxy no servidor resolveria,
  mas sai do plano grátis.
- [Setup] Plano grátis da GNews: 100 pedidos por dia, 1 por segundo, notícias com 12 h de atraso.

## 12. Conclusão

## Figuras a capturar

| N.º | O quê | Fase | Feita |
|---|---|---|---|

## Tabelas a preencher

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Requisitos RF1–RF8 e RT1–RT5 → onde estão implementados | F10 | |
| 2 | Lista de siglas e acrónimos | F10 | |
| 3 | Testes por fase (de docs/relatorio/testes/) | F10 | |
