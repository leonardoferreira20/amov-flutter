# Setup do U-Fetch (Claude Code no terminal do Android Studio)

Guia para cada um montar o ambiente no seu PC (Windows). Assume Android Studio, Flutter e Claude Code já instalados.
Todos os comandos são para o terminal do Android Studio (PowerShell), na raiz do projeto, e foram verificados no PC
do João em 06/12/2026 (Claude Code 2.1.332, Flutter 3.50.1).

## 1. Pré-requisitos
```powershell
git --version
node --version
flutter --version
claude --version
Test-Path "C:\Program Files\Git\bin\bash.exe"
```
- O Node é preciso para os hooks do Ponytail e para o hook do agente `tester` (sem Node, o tester não consegue
  escrever ficheiros); o Git Bash (vem com o Git for Windows) para o hook do Superpowers.
- O `Test-Path` tem de dar `True`. Se der `False`, avisa antes de continuar.

## 2. Clonar
```powershell
git clone https://github.com/leonardoferreira20/amov-flutter.git
cd amov-flutter
```

## 3. Chave da GNews (nunca vai para o git)
```powershell
Copy-Item config\api_keys.example.json config\api_keys.json
notepad config\api_keys.json
```
- Troca `COLOCA_AQUI_A_TUA_CHAVE_GNEWS` pela tua chave (gnews.io). Cada um usa a sua (100 pedidos por dia).
- Android Studio: em Run → Edit Configurations → main.dart, campo **Additional run args**:
  `--dart-define-from-file=config/api_keys.json`.
- No terminal: `flutter run --dart-define-from-file=config/api_keys.json`.
- O Claude Code está proibido de ler ou editar este ficheiro (`deny` no `.claude/settings.json`).

## 4. Plugins (só neste projeto, `--scope local`)
```powershell
claude plugin marketplace add DietrichGebert/ponytail --scope local
claude plugin install ponytail@ponytail --scope local
claude plugin install superpowers@claude-plugins-official --scope local
claude plugin list
```
- Ficam registados em `.claude/settings.local.json`, que está fora do git.
- O aviso "4 userConfig options not yet set" do Ponytail pode ser ignorado.
- Se o `superpowers@claude-plugins-official` não for encontrado, corre `claude plugin marketplace list` e avisa.

## 5. Abrir o Claude Code e verificar
```powershell
claude
```
1. Aceita confiar na pasta (as regras `allow` e o `env` do projeto só valem depois disso).
2. O cabeçalho tem de dizer `Using Opus Plan (from .claude\settings.json)`.
3. `/agents` lista `implementador` e `commits`; ao escrever `/` aparecem `fase`, `checkpoint` e `code-review`.
4. A sessão arranca com o Ponytail em `full` e sem mapa do código. Se propuser a statusline do Ponytail, aceita.
5. Pede "corre flutter analyze" (corre sem perguntar) e "faz git push" (tem de pedir autorização; recusa).

## 6. Fluxo de trabalho
- Antes de começar: `git status` limpo → `git switch <branch>` → `git pull` (a skill `/fase` faz isto).
- Planear ou replanear: plan mode (Shift+Tab). O Diretor usa Opus, mas o esforço fica em `medium`; para planear uma
  fase grande: `/effort` → seta até `high` → tecla **`s`** (só nesta sessão; o Enter gravaria para sempre). (D71)
- Executar uma fase: `/fase F3` (Orquestrador em Sonnet; delega ao `implementador`, uma tarefa de cada vez).
- Fechar uma fase: `/checkpoint F3` (testes, `/code-review`, checklist ao vivo, notas do relatório, commits
  aprovados pelo agente `commits`, push só com "sim").
- Quem faz o quê: `docs/orquestracao/QUADRO.md`. Regras: `CLAUDE.md`.

## 7. Só para o Leonardo (F1, Firebase)
Firebase CLI e FlutterFire CLI (`firebase login`, `dart pub global activate flutterfire_cli`,
`flutterfire configure`) segundo firebase.google.com/docs/flutter/setup — a verificar no momento da F1.

## Atualização de 12/12/2026 (D79)
A chave GNews está agora diretamente em lib/services/news_service.dart, por decisão do utilizador. A secção 3 descreve a configuração anterior: já não é necessário passar --dart-define-from-file. Usar flutter run ou flutter build apk --release. Não divulgar a chave ao partilhar o código.

## Atualização de 12/12/2026 (D80)
A D80 anula a parte da D79 sobre a chave: a chave sai de lib/services/news_service.dart e volta a ser lida com --dart-define-from-file (secção 3 volta a valer). Mantém-se o parâmetro apikey no URL.
