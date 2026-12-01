# Preparação da geração V1 congelada

22/10/2026. Entrega técnica de autoria para BL-012.03, **sem execução de Godot por este agente**. O gerador ativo, Persistence, World, Game, catálogos, projeto, saves e seus consumidores continuam inalterados. Os três scripts novos não fizeram parte do Full03 anterior; a coordenação executou sua validação nativa posteriormente como incremento separado.

## Origem e identidade dos bytes

| Arquivo | SHA256 |
|---|---|
| Origem ativa `scripts/dungeon_generator.gd` | `505e0b88757d8fada44c646f3dcce376c6a6ce1073f9fdef2ce40416efc07b0e` |
| Novo `scripts/generation/dungeon_generator_v1.gd` | `b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d` |
| Novo `tests/capture_dungeon_v1_reference.gd` | `8f8d17da1a27c1df5e6a841e75c41cb18be61e1f167d9235685f6565835227bc` |
| Novo `tests/test_dungeon_v1_compatibility.gd` | `0116a56326fe775ffe4389f110f07c8aea52ae984204001cbab3ea235b9e6bc5` |
| Referência nativa preservada `dungeon_v1_reference01.json` | `9b34ff5114bd5a48284c35d6a5cfae3d48942bcb54326d10e5652e1521a8177b` |

A origem tem7.772bytes. Foi removida **somente** sua primeira linha `class_name DungeonGenerator` com o terminador original,28bytes. O módulo de7.744bytes é idêntico, byte a byte, a todo o restante, incluindo `extends RefCounted`, comentários, constantes, algoritmo, validação, espaços e quebras de linha. Não há normalização de newline, nome global duplicado, delegação ao gerador ativo ou mudança em RNG/ordem de candidatos/ordinais/HP. A auditoria estática está em `dungeon_v1_origin_audit01.json`.

O módulo mantém `GENERATOR_VERSION=1` e os mesmos métodos públicos `generate` e `validate_floor`. Nenhum consumidor o seleciona ainda. Não se deve acrescentar `tile_size`, `tile_origin` ou campos adicionais à saída V1: o digest atual inclui todos os campos e sua serialização.

## Referência finita independente do módulo congelado

O probe importa **somente o gerador ativo atual e o Persistence atual**. Recusa a captura se a origem não tiver o SHA V1 acima ou se o arquivo de saída já existir. Não importa nem executa o módulo congelado, e não lê/grava progresso de jogador.

Os18casos cobrem sementes0/81427/negativa, múltiplos/limites do módulo2147483647, valores positivos e negativos além de2^53 e próximos de int64 com margem explícita para `world_seed+day*997`. Incluem dias distintos, profundidades1/4/5/7/8/12, clamps de andares−7/0/13/999, o par história/infinito no mesmo seed/dia/andar12, infinito13/100/1.000.000. A lista de entradas é literal e conferida separadamente no teste. Não se testa overflow aritmético com esses casos.

Todos os seeds de entrada, efetivo e local ficam em strings decimais. O layout canônico completo fica em uma **string JSON**, preservando a serialização nativa existente sem passar seus números/Vector2i por um round-trip de JSON interpretado. O digest é o contrato atual `JSON.stringify(data,"",true,true).sha256_text()`.

Cada caso registra o layout inteiro, digest, identidade `g1:s…:d…:story|endless:f…`, roster de IDs ordinais com célula/material/HP/tipo numérico e um exemplo de delta: dano parcial no minério0; remoção de outro minério, baú e inimigo. O Persistence ativo valida esse exemplo e sua compatibilidade com o layout. **É contrato puro de dados, não um save real migrado.** Nos pedidos diretos com clamp, a identidade/record usa o andar efetivo gerado; isso não afirma que o loader aceita uma instância de história no andar13 ou0.

Comandos da sequência de captura/validação executada pela coordenação:

```powershell
# Cria a referência uma única vez; recusa arquivo existente.
& $Godot --headless --path . --script res://tests/capture_dungeon_v1_reference.gd

# Lê o JSON preservado; não cria/atualiza a baseline.
& $Godot --headless --path . --script res://tests/test_dungeon_v1_compatibility.gd -- --evidence-root=res://test-results/dungeon-v1-compatibility01
```

O primeiro comando usa por padrão `docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json`, **agora já existente e preservado**. Não executá-lo de novo para substituir essa referência. Pode receber `--output=res://…/outra_referencia.json` nova em docs/evidence ou test-results se houver motivo para uma captura adicional. O segundo aceita `--reference=res://…/arquivo.json` explícito e exige pasta de resultado nova em test-results.

A execução da coordenação em Godot4.7.2 passou: **76 checks/18 casos** no probe (`.local-checkpoints/dungeon_v1_reference01.txt`), e **921 checks/18 casos/0 falhas** na compatibilidade (`.local-checkpoints/dungeon_v1_compatibility01.txt`, relatório `test-results/dungeon-v1-compatibility01/report.json`). O relatório aponta o SHA exato da referência acima e mantém os hashes antes/depois. Esta é evidência nativa da coordenação, verificada aqui por leitura; não uma execução independente deste agente ou QA externo.

## Compatibilidade e limites da prova

O teste de compatibilidade importa **somente V1 congelado**, sem usar Generator/Persistence ativos como esperado. Compara com o JSON fixo: bytes canônicos completos e digest, seed efetivo/local, normalização literal de profundidade, identidade reconstruída por fórmula V1 independente, todos os IDs e seu HP/material/célula/tipo de origem. As comparações de números JSON validam componentes inteiros explicitamente; não dependem de igualdade de arrays com floats após parse. Exemplos de HP/removidos conservam os IDs existentes e distintos.

O teste também fixa o SHA do corpo V1 e a proveniência da referência. Continua utilizável quando o gerador ativo mudar de versão: não requer que o ativo permaneça V1, enquanto o **probe** só serve para capturar esta origem antiga antes dessa mudança. A captura preservada e o teste registram a versão de Godot; uma futura mudança de RNG/serializador no motor pode alterar a reconstrução mesmo com o arquivo V1 intacto e será detectada no corpus, sem alegar garantia para todo motor/seed/plataforma.

Esta preparação **não** implementa dispatcher V1/V2, distribuição retangular, reserva de passagem/células grandes, seleção de versão por save/dia, migração1–3/4, load/save real, recuperação sem perda, compatibilidade de dispositivos ou publicação. Esses passos seguem o plano `resource_generation_plan02.md` e dependem de liberação técnica posterior. O caminho antigo de recuperação que limpa deltas não se torna migração segura por existir esta cópia. Nenhuma conclusão de E1/BL-012.03 é inferida desses scripts.

Fontes protegidas reconferidas na auditoria: gerador ativo `505e0b…`, Persistence `d11b95…`, World `793ad9…`, Game `f3ae41…`, `project.godot` do usuário `5bb294…`. Nenhuma edição foi feita nesses arquivos.
