# Sucessor06: regressão80 explícita

29/10/2026. A coordenação preservou a falha da rodada73 em `test_social_flow`: sua fixture mudava o dia diretamente sem atualizar o contexto de exploração. Este sucessor acrescenta somente o overlay para o novo teste social e torna permanentes os dez focais nomeados abaixo. **Fontes propostas/revisadas; nenhuma chamada de Godot foi executada por este agente.** O comando normal não é substituído por esta entrega.

- [Worker06](../../../../tools/run_save5_release_regressions_v6.py)
- [Wrapper06](../../../../tools/test-save5-v6.ps1)
- [Template06 pendente](output_inventory06.json)
- [Recibo e verificações de fonte](source_handoff02.json)
- [Derivação reproduzível dos novos arquivos](build_runner06.py), que recusa sobrescrever saídas existentes

## Seleção efetiva das oitenta suítes

`EXPECTED_SUITE_COUNT` deriva de `70 + len(FOCUSED)`, exigindo as dez entradas explícitas. Não é somente uma troca do número exibido. O validador exige nomes, ordem, fontes, modos e todos os metadados correspondentes. Cada uma das 70 linhas históricas de04 permanece literalmente igual como objeto, acrescida apenas do overlay `execution`; o manifesto70 e os hashes originais continuam imutáveis.

| Linha histórica | Overlay de execução |
| --- | --- |
| `test_save_v4` | `test_save_v5`, com relatório real `save_v5_spec.json` |
| `test_social_state` | `test_social_state_v5`, sem relatório persistente |
| `test_social_flow` | `test_social_flow_v5`, sem relatório persistente; a coordenação acrescenta somente o rebase de exploração após mudar o dia da fixture, mantendo suas assertions |

Os sucessores de mineração publicação/precisão já existentes permanecem com seus pins fixos. Nenhuma fonte social original é modificada ou chamada de fonteV5. O worker não implementa a correção social; exige o arquivo sucessor e seu pin antes de rodar.

Os **dez focais adicionais**, nesta ordem, são:

1. `test_dungeon_exploration_state`
2. `test_save_v5_compatibility`
3. `test_dungeon_save5_main_flow`
4. `test_save5_cache_guards`
5. `test_dungeon_codec_type_guards`
6. `test_save5_unsupported_write_guards`
7. `test_dungeon_layout_codec`
8. `test_dungeon_proof_session`
9. `test_dungeon_floor_view`
10. `test_dungeon_floor_view_roster`

Todos recebem `--evidence-root=<pasta-nova-da-suite>`. A aceitação dessa opção foi lida nas nove fontes presentes no checkout original e em `test_dungeon_codec_type_guards.gd` da worktree isolada; não foi presumida. Nenhum deles escreve um caminho fixo de relatório fora da raiz nova. Os pins observados nessa leitura são testemunhos de fonte, não pins finais: os **13 pins dinâmicos** correspondem aos três sucessores e dez focais e continuam pendentes no template até o freeze deliberado na worktree.

## Preservação e execução

O worker06 importa literalmente `FixedReports`, `protected_paths`, `snapshot`, `run_one` e `write_json` do helper04 `2606dd9d`; não copia ou altera essas implementações. O filtro continua `SCRIPT ERROR:|ERROR:|FAIL:|WARNING:`. Logs completos, exit code, timeout, cópia dos novos outputs e restauração dos relatórios anteriores permanecem no mesmo caminho de controle.

Os 24 caminhos fixos históricos e o novo `save_v5_spec.json` formam uma união auditada de 25. Há 24 caminhos efetivamente transacionados nas 22 suítes com relatório fixo, trocando somente a saída do sucessor Save5. Não há output social inventado, backup recursivo ou perda deliberada de relatório anterior. Fonte antiga, pointer/catálogo normal e arquivos05 também são congelados antes/depois.

O worker06 verifica que o worker05 `8c0e5c9e`, wrapper05 `c8902dae` e template05 `98b27ebd` continuam exatos. Esses predecessores e as tentativas anteriores não foram sobrescritos para esconder a falha73. O novo selo final pertence somente ao worker06/wrapper06.

## Comandos após fontes estáveis

Copiar os novos arquivos para a worktree isolada, concluir os fixes e só então emitir um novo sibling:

```powershell
python ./tools/run_save5_release_regressions_v6.py --finalize-inventory --inventory res://docs/evidence/e1_save5_20261029/runner_source02/output_inventory06.json --finalized-output res://docs/evidence/e1_save5_20261029/runner_source02/output_inventory06_final01.json
```

O finalizador não executa testes e não aprova runtime/arte. Recusa sobrescrever um inventário existente. O SHA retornado deve ser passado explicitamente ao preflight e ao wrapper; nenhum pin dinâmico é fabricado a partir de uma fonte ainda em correção.

```powershell
python ./tools/run_save5_release_regressions_v6.py --preflight-only --inventory res://docs/evidence/e1_save5_20261029/runner_source02/output_inventory06_final01.json --inventory-sha <SHA_RETORNADO>
./tools/test-save5-v6.ps1 -GodotPath '<Godot console real>' -EvidenceRoot res://test-results/save5_release80_01 -InventoryReference res://docs/evidence/e1_save5_20261029/runner_source02/output_inventory06_final01.json -InventorySha256 '<SHA_RETORNADO>'
```

O wrapper resolve executáveis como no fluxo05, usa subprocesso nativo oculto sem shell, captura stdout/stderr simultaneamente e faz preflight antes da importação. Uma rodada completa é **importação + 80 suítes**, não 80 incluindo a importação. Pastas de evidência devem ser novas; não há exportações ou capturas.

A API direta continua `--godot <executável> --output res://test-results/<novo> --inventory <sibling06> --inventory-sha <sha> [--timeout 600]`. O worker não importa; a coordenação precisa usar o wrapper ou preparar a importação do snapshot exato. Templates pendentes são recusados antes de iniciar qualquer suíte.

## Limite da entrega

AST Python/PowerShell, preservação dos artefatos04/05, roster80, mapeamento13 e contraprovas de inventário foram conferidos sem motor. Ainda faltam execução80 e seus pareceres para qualquer promoção do comando normal. Este pacote não corrige Game, altera saves, publica arte ou encerra E1. Não há outra variante de runner planejada após este contrato06; alterações de fonte exigem um novo sibling de inventário, não regravar os registros anteriores.
