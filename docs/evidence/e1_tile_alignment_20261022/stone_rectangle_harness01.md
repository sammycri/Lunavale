# Handoff do harness retangular

22/10/2026. Implementação de teste, sem Godot pelo autor. Root executará controle 2×2 e os ensaios retangulares após os respectivos gates nativos da arte. Nenhum Main, World, Game, gerador, codec, catálogo, asset, runner ou projeto foi alterado nesta entrega.

| Fonte | SHA-256 |
| --- | --- |
| Base anterior `test_large_stone_2x2_flow.gd` | `b30c1b1bfc7f32c86efd62b2cf7efe2163440229751fe1907ce284e38583c740` |
| Base refatorada `tests/test_large_stone_2x2_flow.gd` | `48cde8a6850df6dfe2e26d7fa140a4c8b8465d6e2aa51d554a60d75d074e182e` |
| Filho novo `tests/test_stone_rectangle_flow.gd` | `226be2fa61e5de28b68ce05dac6b96aa0311c3f3b4a5823f19aaf7023b56688b` |

## Contrato e preservação do padrão

A base ganhou getters de tamanho, label, pares, ordens e contagem de consultas, mais o validador virtual do tamanho declarado. O filho só fornece esses dados e seu próprio hash; herda aproximação, InputEvents, captura, oráculo de face, seleção, relógio, HP/custo, vizinho, PNG e teardown. Não duplica o fluxo de mais de 400 linhas.

O padrão permanece2×2: mesma constante `PAIRS`, seus12pares na mesma ordem, células na ordem origem/direita/baixo/diagonal e24permutações×4células=96queries. Centro/reserva, busca da sala6×6, candidato/vizinho, extremos de depleção e nomes dos IDs padrão continuam iguais. Condições de todos os asserts anteriores permanecem, com dimensões/contagens parametrizadas; foi acrescentada conferência da fórmula do perímetro. CLI duplicada e `fixture` de tipo diferente de bool agora recusam explicitamente, sem alterar chamadas válidas existentes.

| Perfil aceito pelo filho | Reserva | Pares de imagem | Consultas puras | Células de depleção relativas |
| --- | --- | --- | --- | --- |
| stone2×1 real | 64×32 | 10 (2Sul+2Norte+1Leste+1Oeste+4diagonais) | 2ordens×2células=4 | `(0,0)` e `(1,0)` |
| stone1×2 real | 32×64 | 10 (1Sul+1Norte+2Leste+2Oeste+4diagonais) | 2ordens×2células=4 | `(0,0)` e `(0,1)` |

O centro é `origin*32+size*16`, a reserva `size*32`. Perfil precisa existir em `res://assets/art/`, declarar material stone e `fixture=false` booleano, um dos dois tamanhos exatos e PNG real com SHA correspondente; caminhos sintéticos e fontes de teste são recusados. O filho não aceita2×2/1×1, frações, eixos fora do conjunto ou ausência de perfil. A família corporal continua carregada pelo gate real de cinco rasters distintos por vista; nenhuma regra de arte/pega é afrouxada.

Cada par executa dois ciclos starter60 com HP20: um token/contato por input,475ms/140|190 literais, HP20→19→18, custo4 por contato, todos os cinco keys e retorno idle. O recurso e o vizinho permanecem inteiros para revisão artística. IDs/condições do filho incluem2x1 ou1x2; relatório/casos incluem `tile_size`, contagens esperadas, fontes/hashes reais e apresentação observada. Agrupar evidência por perfil/hash/tamanho/caso, sem misturar os dois diretórios.

O oráculo de face usa o JSON autorado, canvas/raster/arredondamento/anchor/altura e matemática própria de projeção/clamp. Não chama o helper de feedback para calcular o esperado. Aproximação termina pela primeira diferença física de movimento; sem atribuições de herói/câmera/direção após o spawn declarado. O parent PNG continua original960×540, SHA pré-encoder e confirmação dos pixels após decode, join antes do relatório; `--capture` em headless é recusado.

A mina é caso lógico separado: terreno V1 real preservado, colocação study explícita com tamanho correspondente, duas células extremas do mesmo ID/HP2→1→0, ledger por passo com regeneração/custo4, vizinho intacto, recompensa uma vez, terceiro input vazio com custo0/um token/sem marcador/repetição, reserva inteira ausente/liberada e caminhada real por cada célula. Sala do recurso tem margem2 (6×5 ou5×6); vizinho tem margem1. Falta de área acessível falha o caso, sem editar terreno ou reposicionar o ator para passar. IDs study não certificam distribuição, save/reload, migração ou gerador V2.

## Comandos do root

Controle lógico2×2 com fontes reais existentes e pasta inédita:

```powershell
& $GodotConsole --headless --path . --script res://tests/test_large_stone_2x2_flow.gd -- --family-profile=res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json --tile-resource-profile=res://assets/art/tile_resources_v1/large_family01/stone_2x2/take02/variant_pending02.json --evidence-root=res://test-results/tile-resource-20261022/stone2x2_refactor_control01
```

Para cada retângulo, `$tileProfile` deve ser o **path congelado informado pelo autor e liberado no gate nativo**, sem usar `geometry_design01.json` como variante pronta. `$runRoot` precisa ser pasta nova e distinta para2×1/1×2:

```powershell
& $GodotConsole --headless --path . --script res://tests/test_stone_rectangle_flow.gd -- --family-profile=res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json "--tile-resource-profile=$tileProfile" "--evidence-root=$runRoot"
```

Para os PNGs GPU, retirar `--headless` e acrescentar `--capture`, mantendo fonte e pasta explícitas. A execução sem `--capture` é prova lógica, sem alegar imagens. Os dados são gravados em `$runRoot/timeline.json` e PNGs originais nas pastas dos casos quando solicitados. Nenhum fallback cria imagem ou converte fonte pequena/espelhada em arte retangular.

O autor entregou os paths abaixo depois do freeze dos harnesses; são candidatos, não aprovação herdada:

| Perfil em `res://assets/art/tile_resources_v1/large_family01/` | SHA-256 | Estado informado pelo autor |
| --- | --- | --- |
| `stone_2x1/take01/variant_pending01.json` | `cbd2708d03b32ffb250fef38da0e46c5531d01348765808b81913eecfc03aa28` | Em leitura pelo QA; aguardar liberação do root/QA antes de Main. |
| `stone_1x2/take01/variant_pending01.json` | `1022ee79f1504a0b5d2b9e34651e1d2313731d6a5dd9c77dae327d4346c278a4` | **Retido pelo autor** em contexto por leitura de lasca erguida; não usar como arte aceita ou avançar ao Main sem decisão do root/QA. |

Conferência estática auxiliar por matemática finita encontrou12/96 para2×2 e10/4 em ambas as formas, com todos os pares partindo de célula externa. Não foi execução do GDScript nem QA independente. Main permaneceu `90904303…`, familyflow `14c91532…` e projeto `5bb294f9…` na leitura final. Nenhum aceite artístico, outra taxa/tier/material ou publicação decorre apenas destes testes.


## Controle nativo executado pelo root

Após revisão do diff/importação limpa, o default2×2 passou27.388checks/12casos/1.056estados/0falhas. A [comparação](perimeter_control01/comparison.json) com o fluxo anterior preserva literalmente todos os campos dos12casos salvo o novo campo informativo tile_size;24contatos e96consultas puras são exatos. Métodos, asserts de input/custo/HP e comportamento padrão foram conservados. Os [brutos](archives18/perimeter_control2x2.json.gz) e console ficam preservados. Esta execução não é aceite dos retângulos nem capturaGPU. A geometria pura2×1 passou483checks, sem aprovação artística por número; Main retangular depende do parecer da fonte.
