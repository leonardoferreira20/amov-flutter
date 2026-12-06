# Relatório de testes — Fn <nome da fase>

Modelo: "Test Completion" (ISO/IEC/IEEE 29119-3), secções do "Test Summary Report".

## 1. Identificação
Fase · data · branch · commit base (`git log -1 --oneline`) · autor: agente `tester`.

## 2. Âmbito e objetivo
O que foi testado (requisitos RF/RT e "feito quando" do cartão) e o que ficou de fora.

## 3. Tipos de teste e ambiente
Unit / widget · Flutter <versão> · `flutter test` · dependências simuladas usadas.

## 4. Casos de teste
| ID | Requisito | O que verifica | Tipo | Ficheiro | Resultado |
|---|---|---|---|---|---|
| Fn-T1 | RF… | … | unit | `test/…` | passou / falhou |

## 5. Métricas
Testes novos: n (5–10) · passaram: n · falharam: n · total da suite depois: n · `flutter analyze`: resultado.

## 6. Anomalias
| ID | Teste | Esperado | Obtido | Causa provável | Gravidade | Decisão e estado |
|---|---|---|---|---|---|---|

## 7. Riscos e limitações
O que não foi testado e porquê (ex.: Firebase real, API real, dispositivo físico).

## 8. Critério de saída e conclusão
Todos os testes verdes? Anomalias resolvidas ou aceites? A fase pode fechar: sim / não (porquê).
