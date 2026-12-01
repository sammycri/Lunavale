# Controle grande com família V3 atual32

Entrega de código em24/10/2026. O autor não ligou Godot, serviço ou GUI. Root deve compilar e executar com o perfil completo32 real quando existir. Nenhum perfil ou gate foi fabricado. `handoff01.json` pina o novo harness, os parents congelados, reader/factory/runtime e as três variantes reais existentes; suas referências não inferem aprovação nova da arte.

Novo arquivo: `tests/test_mining_family_v3_large.gd`. Herança: novo → `test_stone_rectangle_flow.gd` → `test_large_stone_2x2_flow.gd` → `test_mining_family_flow.gd`. Os métodos de aproximação natural, pares retangulares, `_large_case`, `_frame` mineral, PNG960×540/preencoder/decode, oráculo geométrico próprio, relógio475/140|190, HP/custo, query/permutations e mina/depleção/empty guard/caminhada permanecem herdados. Nenhum parent, Main, fonte nativa, ponteiro, catálogo ou project.godot foi editado nesta entrega.

O novo código substitui somente leitura V3 completa com textures de PNG bruto, factory MainV3 com resolver importado real, argv/pins, seleção dos três tamanhos e ordens2×2, foco persistente e fechamento do report. `Source.read` continua impondo cinco regiões/pixels corporais reais por vista. `FamilyV3.validate_profile_v3` exige a família completa32 e seus gates atuais, sem fallback. Dimensões vindas do JSON aceitam inteiros ou floats integrais finitos; recusam bool, fração e valores fora dos três footprints.

| Processo | Footprint | Pares | Contatos | Queries puras | Reserva |
|---|---|---:|---:|---:|---|
| 1 | 2×2 | 12 | 24 | 96 | 64×64 |
| 2 | 2×1 | 10 | 20 | 4 | 64×32 |
| 3 | 1×2 | 10 | 20 | 4 | 32×64 |

São32casos e64contatos artísticos entre os três processos. Cada processo também exige o caso lógico separado da mina1: HP2 compartilhado em células extremas, dano/recompensa únicos, vizinho intacto, input vazio após quebra sem custo/dano/recompensa/marcador e caminhada real por todas as células liberadas. Queries puras não contam como caminhada. A família configurada contém32pares; a matriz grande exercitada é estritamente starter60, dois ciclos HP20 por par. Não se afirma exercício de cobre/ferro/lunar ou taxas30/144 em pedras grandes.

Argumentos aceitos, todos obrigatórios salvo `--capture`:

```text
--family-profile=res://<perfil32real.json>
--family-profile-sha=<SHA256 exato>
--tile-resource-profile=res://assets/art/<variantegrande.json>
--evidence-root=res://test-results/<pasta-inédita>
--capture
```

Duplicatas, opções desconhecidas, arquivo/caminho não existente, SHA divergente, output existente, tamanho1×1 e captura headless são recusados. Não há seletor de tiers/taxas para este controle. Sem `--capture`, o processo é lógico e não declara PNG. Com captura, a janela precisa adquirir foco real; qualquer saída posterior fica marcada permanentemente, interrompe novos casos e falha os critérios finais. O report declara apenas se o monitor chegou a ser armado. A pasta de save é inédita e isolada; override prévio ocupado é recusado, e o valor original é restaurado no teardown.

Root deve usar três processos separados, um para cada `existing_literal_variant_refs` do handoff, com o mesmo perfil32/SHA e outputs distintos. Comando lógico de referência, variáveis preenchidas pelo root com arquivos reais:

```powershell
& $GodotConsole --headless --path . --script res://tests/test_mining_family_v3_large.gd -- "--family-profile=$familyProfile" "--family-profile-sha=$familySha" "--tile-resource-profile=$largeVariant" "--evidence-root=$freshRunRoot"
```

Para capturaGPU, retirar `--headless` e acrescentar `--capture`. O único resultado autoral até aqui é código e uma conferência aritmética independente dos perímetros12/10/10; ela não executa GDScript. Compilação, execução, PNGs e QA independente ficam explicitamente pendentes. O relatório runtime inclui pins, configuração32 observada, matriz efetivamente exercitada, contagens, mina, foco, hashes antes/depois, ponteiro normal antes/depois e `publication:false`. Esta entrega não certifica geração, save/reload/migração, aprovação visual ou publicação.
