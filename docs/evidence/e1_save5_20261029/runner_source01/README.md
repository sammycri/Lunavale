# Runner73 opt-in — fontes propostas e freeze explícito

29/10/2026. Novo sucessor de validação para a worktree Save5/V2. **Não substitui `tools/test.ps1` nem ativa Save5 no checkout normal. Nenhum Godot foi executado por este agente.** A execução e a decisão sobre promoção continuam da coordenação após revisão e gates.

[Worker novo](../../../../tools/run_save5_release_regressions.py), [wrapper novo](../../../../tools/test-save5.ps1), [template de inventário05](output_inventory05.json), [recibo de fonte](source_handoff01.json).

## Fonte histórica preservada e reutilizada

O worker importa via `importlib` o `tools/run_mining_release_regressions.py` exato, SHA256 `2606dd9d1c551a96ded92a845f545355c04ac55ff60ab3a224a683edca012a43`. `FixedReports`, `protected_paths`, `snapshot`, `run_one` e `write_json` são as funções/classes daquele módulo, sem cópia ou monkeypatch. `run_one` continua recusando logs com `SCRIPT ERROR:|ERROR:|FAIL:|WARNING:`, retendo logs completos, exit code/timeout e transacionando cada relatório fixo no `finally`.

O manifesto histórico70 `96e39428` e o [inventário04](../../e1_closure_20261024/mining_release_tools_source_revision04/suite_output_inventory04.json), `b34efd25`, ficam imutáveis. Cada uma das 70 linhas de05 preserva **todos** os campos de04, incluindo nome, fonte/SHA original, modos, argumentos e declarações dos outputs. Um objeto novo `execution` registra a seleção efetiva. Qualquer diferença fora desse overlay e dos três novos cartões de suíte é recusada pelo validador.

As duas substituições de mineração já aceitas continuam pinadas: publicação `_v3` (`f018e5d4`) e precisão `_v3` (`61a033bd`). As duas novas substituições são explícitas:

| Linha histórica preservada | Execução Save5 | Saída fixa |
| --- | --- | --- |
| `test_save_v4` | `test_save_v5` | `res://test-results/save_v5_spec.json`, declarado no overlay. O histórico `save_v4_spec.json` continua congelado antes/depois, sem ser chamado de saída do sucessor. |
| `test_social_state` | `test_social_state_v5` | Nenhum relatório persistente, como04 e a fonte original. Não inventar `social_state.json`. |

Acrescentam-se somente `test_dungeon_exploration_state`, `test_save_v5_compatibility` e `test_dungeon_save5_main_flow`, todos com `--evidence-root` próprio novo. Resultado esperado: **73 suítes**, 70 posições históricas e três focais. Os outputs de prova isolada adicionais não foram incluídos nesta lista.

Os 24 caminhos históricos fixos entram na auditoria antes/depois; o novo `save_v5_spec.json` acrescenta um caminho à união protegida (25). As execuções ainda transacionam 24 arquivos fixos em 22 suítes: substituem o antigo output V4 pelo novo V5, sem backups recursivos de diretórios. O worker não usa os antigos campos `existing`/SHA dos relatórios como estado corrente: registra e restaura os bytes/presença observados no início da execução atual, conforme o helper original.

## Finalização deliberada antes de executar

`output_inventory05.json` é template com estado `pending_finalization`; seus cinco pins dinâmicos são `null`. **Ele não pode iniciar importação ou testes.** Copiar as fontes novas para a worktree, concluir fixes e revisão de sintaxe, e então emitir um **novo sibling** com:

```powershell
python ./tools/run_save5_release_regressions.py --finalize-inventory --inventory res://docs/evidence/e1_save5_20261029/runner_source01/output_inventory05.json --finalized-output res://docs/evidence/e1_save5_20261029/runner_source01/output_inventory05_final01.json
```

O finalizador exige que os 70 scripts históricos ainda correspondam aos pins04, que os dois sucessores de mineração permaneçam exatos e que os cinco scripts novos/sucessores existam. Pina seus bytes e os dois novos arquivos de runner/wrapper. Não modifica o template ou um sibling já existente, não executa motor e não concede aceite de runtime/arte. Retorna o SHA256 do sibling; fonte alterada depois desse freeze exige outra finalização explícita em novo sibling, preservando o anterior.

Preflight sem motor:

```powershell
python ./tools/run_save5_release_regressions.py --preflight-only --inventory res://docs/evidence/e1_save5_20261029/runner_source01/output_inventory05_final01.json --inventory-sha <SHA256_RETORNADO>
```

Execução pela coordenação, após revisão de fonte/consumidores:

```powershell
./tools/test-save5.ps1 -GodotPath '<Godot console real>' -EvidenceRoot res://test-results/save5_release73_01 -InventoryReference res://docs/evidence/e1_save5_20261029/runner_source01/output_inventory05_final01.json -InventorySha256 '<SHA256_RETORNADO>'
```

O wrapper resolve Godot/Python como o fluxo canônico04, usa subprocesso nativo sem shell/console visível, captura stdout/stderr simultaneamente e exige fontes/diagnósticos estritos. Executa Python-version → preflight de fontes → importação → worker73. A pasta externa precisa ser nova e estritamente dentro de `test-results`; nenhuma captura ou exportação. Uma execução completa corresponde a importação mais 73 chamadas de suíte (74 chamadas de Godot), não “73 mais uma suíte escondida”.

A API direta do worker é `--godot <binário> --output res://test-results/<novo> --inventory <res://sibling-finalizado> --inventory-sha <sha> [--timeout 600]`. O worker não importa/exporta: essa responsabilidade é do wrapper. Para execução direta, a coordenação precisa já ter importado o snapshot exato. O timeout é finito e positivo por suíte. O worker para na primeira falha e ainda registra/valida restauração e fontes, conservando as tentativas.

## Revisão de fonte desta entrega

AST Python e parser AST PowerShell passaram, sem executar Godot. O selfcheck de fonte confirmou os cinco objetos helper importados, template73 e 13 adulterações de contrato recusadas (nome/fonte, pin histórico, outputs, modos, seleção, tamanho e estado de finalização). Não se alega teste da regressão73 ou de transações novas no motor. O helper de restauração/processo continua exatamente o já testado em24/10.

O finalizador não foi executado nesta entrega: `test_social_state_v5.gd` ainda não existia no checkout original no momento da revisão. A coordenação declarou que o sucessor muda somente a assertion de schema4 para5; a linhagem/conteúdo precisa de sua revisão independente antes do freeze. Fontes de Facade/compat/Main continuam sob possíveis fixes de sintaxe/runtime, por isso não foram fingidos pins finais.

Somente os novos arquivos desta infraestrutura e seus docs/inventário foram criados. `tools/test.ps1`, worker04, inventário04, manifesto70 e os consumidores normais permanecem intactos por este agente. Eventual promoção do comando normal será outro passo concreto após o gate73.
