# Padrão de commits do U-Fetch

O agente `commits` lê este ficheiro antes de cada commit e segue-o à letra.

## Regras
- Um commit por tema (uma feature, uma correção, testes, docs); nunca misturar temas nem trabalho de outra pessoa.
- 1.ª linha: `tipo(âmbito): resumo` em PT-PT, no imperativo, até 72 caracteres, sem ponto final.
- Tipos: `feat` (funcionalidade), `fix` (correção), `test` (testes), `docs` (documentação e relatório),
  `chore` (configuração, dependências, estrutura), `refactor` (reorganizar sem mudar comportamento).
- Âmbito: a fase ou a área — `F3`, `home`, `favoritos`, `setup`…
- Linha em branco e corpo com 3 linhas:
  - `O quê: …`
  - `Porquê: …`
  - `Validação: flutter analyze OK; flutter test OK (n testes)` (ou o que foi verificado ao vivo).
- Sem linha `Co-Authored-By` nem outras assinaturas.
- Nunca commitar `config/api_keys.json`.

## Exemplo

```
feat(F3): pedir notícias por categoria à GNews

O quê: NewsService.topHeadlines com header X-Api-Key e tratamento de 401/403/429/5xx.
Porquê: RF2/RF3; a Home e a lista por categoria usam este serviço.
Validação: flutter analyze OK; flutter test OK (12 testes).
```

## Como o agente faz cada commit
1. `git add <ficheiros desse commit>` (nunca `git add .` nem `git add -A`).
2. `git commit -m "<1.ª linha>" -m "<corpo com as 3 linhas>"`.

Push nunca pelo agente: só a sessão principal, depois de "sim" explícito de quem usa a sessão.
