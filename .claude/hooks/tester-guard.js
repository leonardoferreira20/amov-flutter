#!/usr/bin/env node
// Hook PreToolUse do agente tester: só deixa escrever em test/ e docs/relatorio/testes/ (D72, D74).
// shortcut: não vê escritas feitas por Bash/PowerShell (ex.: redirecionamentos); se acontecer, juntar esses matchers.
'use strict';
const path = require('path');

const PERMITIDOS = ['test/', 'docs/relatorio/testes/'];

let input = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (c) => { input += c; });
process.stdin.on('end', () => {
  let data;
  // Tira um BOM inicial (o PowerShell acrescenta-o ao texto enviado por pipe).
  if (input.charCodeAt(0) === 0xfeff) input = input.slice(1);
  try { data = JSON.parse(input); } catch { return negar('entrada do hook inválida'); }
  const alvo = data.tool_input && (data.tool_input.file_path || data.tool_input.notebook_path);
  if (!alvo) return negar('caminho do ficheiro em falta');
  const raiz = process.env.CLAUDE_PROJECT_DIR || data.cwd;
  const rel = path.relative(raiz, path.resolve(raiz, alvo)).split(path.sep).join('/');
  if (PERMITIDOS.some((p) => rel.toLowerCase().startsWith(p))) process.exit(0);
  negar(`o tester só escreve em test/ e docs/relatorio/testes/ (pedido: ${rel}). ` +
        'Se encontraste um erro no código, regista-o como anomalia no relatório.');
});

function negar(motivo) {
  process.stdout.write(JSON.stringify({
    hookSpecificOutput: { hookEventName: 'PreToolUse', permissionDecision: 'deny', permissionDecisionReason: motivo },
  }));
  process.exit(0);
}
