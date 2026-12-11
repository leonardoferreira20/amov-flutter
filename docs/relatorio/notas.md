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

## 4. API de notícias
- [Setup] GNews v4 escolhida em vez da NewsAPI: pt e en, 9 categorias, `id` próprio, pesquisa (D17).
- [Setup] A GNews não devolve autor: mostra-se a fonte (`source.name`).

## 5. Firebase e persistência
- [F2] Sem `id` da GNews, o id da notícia é o url codificado (`Uri.encodeComponent`), porque o '/' não é válido num
  id de documento do Firestore (`users/{uid}/favorites/{id}`).

## 6. Funcionalidades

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

## 9. Execução e entrega
- [Setup] Desenvolvimento com Claude Code: Diretor (plan mode), Orquestrador, subagentes `implementador` e
  `commits`; regras em `CLAUDE.md` e permissões em `.claude/settings.json`.

## 10. Dificuldades encontradas
- [F0] A 1.ª compilação Android demorou ~8 min, porque o Gradle instalou o NDK 28.2, as plataformas 35/36 e o CMake
  3.22.1; para iterar nos ecrãs usa-se o Chrome e o emulador fica para a checklist de cada fase.
- [F2] A F1 e a F2 correram em paralelo na mesma pasta e ambas mexem no `main.dart`: a F2.7 foi feita antes de a F1
  lhe juntar o Firebase, e os commits separam os ficheiros de cada fase.

## 11. Limitações e oportunidades de melhoria
- [Setup] A chave da GNews fica dentro do APK (qualquer solução só no cliente fica); um proxy no servidor resolveria,
  mas sai do plano grátis.
- [Setup] Plano grátis da GNews: 100 pedidos por dia, 1 por segundo, notícias com 12 h de atraso.

## 12. Conclusão

## Figuras a capturar

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Gaveta de apps do Android com o ícone "U-Fetch" | F0 | |
| 2 | Navegação base: separadores Início e Categorias, em PT | F2 | |

## Tabelas a preencher

| N.º | O quê | Fase | Feita |
|---|---|---|---|
| 1 | Requisitos RF1–RF8 e RT1–RT5 → onde estão implementados | F10 | |
| 2 | Lista de siglas e acrónimos | F10 | |
| 3 | Testes por fase (de docs/relatorio/testes/) | F10 | |
