# Plugins e ferramentas — guia rápido

Comandos escritos na sessão do Claude Code (os que começam por `/`) ou no terminal (blocos `powershell`).
As regras do `CLAUDE.md` têm sempre precedência sobre os plugins.

## No fluxo de cada fase
| Momento | Comando | Para quê |
|---|---|---|
| Início da fase | `/fase Fn` | Rotina "antes de começar" + delegar tarefas ao `implementador` |
| Planear ou replanear | plan mode (Shift+Tab) | Diretor em Opus; planos vão para `docs/orquestracao/FASES.md` |
| Fim da fase | `/checkpoint` | analyze, test, `/code-review`, tester, checklist, notas, commits |
| Depois do checkpoint | `/session-report` | Relatório HTML de tokens, subagentes e pedidos mais caros (cap. 8 e defesa) |

## Ponytail (sempre ativo, modo `full`)
| Comando | Quando usar |
|---|---|
| — | Nada a fazer: as regras "solução mais pequena que resolve tudo" já entram em cada sessão |
| `/ponytail-review` | 2.ª revisão do diff numa fase grande, além do `/code-review` |
| `/ponytail-debt` | Antes da F9/F10: lista os `shortcut:` deixados para depois |
| `/ponytail-audit` | Uma vez, perto da entrega (F9): auditoria do repositório inteiro; gasta mais tokens |
| `/ponytail lite` · `/ponytail full` | Mudar o modo só nesta sessão; `stop ponytail` desliga |
| `/ponytail-help` | Lembrar os comandos |

Barra de estado (opcional, pessoal): mostra `[PONYTAIL]` no `claude` do terminal; aceita quando a sessão a propuser.

## Superpowers (ativa-se sozinho)
| Situação | O que pedir |
|---|---|
| Bug ou teste a falhar sem causa óbvia | "usa o systematic-debugging" — procura a causa antes de corrigir |
| Antes de dizer que uma tarefa está feita | "usa o verification-before-completion" — prova com analyze/test |
| Ideia nova ainda vaga | "usa o brainstorming", de preferência em plan mode |

Não usar (proibido no `CLAUDE.md`): worktrees, agentes em paralelo, commits feitos pelo Superpowers e planos em
`docs/superpowers/`.

## Opcionais e pessoais (só no PC de quem os instalou)
| Ferramenta | Arrancar | Quando usar |
|---|---|---|
| Agent Flow | `npx agent-flow-app` → abrir `http://127.0.0.1:3001` | Ver os subagentes a trabalhar ao vivo durante `/fase` ou `/checkpoint` |
| Aspire Dashboard | ver abaixo → abrir o link de login do terminal | Ver tokens, custo e a árvore de cada pedido (com subagentes) em direto |

```powershell
$env:ASPIRE_CLI_TELEMETRY_OPTOUT='true'; $env:ASPIRE_DASHBOARD_TELEMETRY_OPTOUT='true'; npx -y @microsoft/aspire-cli dashboard run
```
O Aspire só recebe dados se o `~/.claude/settings.json` pessoal tiver as variáveis `CLAUDE_CODE_ENABLE_TELEMETRY` e
`OTEL_*` (não funcionam no `.claude/` do projeto); abrir uma sessão nova depois de o arrancar. Fechar o Aspire apaga
o histórico.

## Instalar (uma vez por PC)
Ponytail, Superpowers e o hook do tester: ver `docs/SETUP.md`. Session Report:
```powershell
claude plugin install session-report@claude-plugins-official --scope local
```
