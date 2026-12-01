# Seleção da célula da picareta

`scripts/mining_cell_selector.gd` extrai as oito projeções do candidato de mineração. `select_cell(intent, pointer)` recebe um WorkIntent validável da picareta, com tier de 0 a 3, e a posição bruta de mira em coordenadas do mundo. O chamador fornece a posição congelada no início do golpe, inclusive quando o WorkIntent descartou `pointer_point`. `Vector2.INF` representa ausência de mira explícita.

O resultado contém `origin` e `head` como `Vector2`, `reached` e `requested` como `Vector2i`, `accepted` como `bool` e `schema` com valor `mining_cell_selector_v1`. Leste também retorna `east_band` com a faixa do pé no tile. A fase em Y usa módulo positivo para que mapas em coordenadas negativas preservem as três faixas do candidato. Os extremos de fase 13 e 19 pertencem à faixa central.

A projeção usa o deslocamento fixo por direção e, a leste, por faixa. Mantém precisão escalar antes de converter cada eixo em uma célula de 32 pixels. Com mira explícita, aceita qualquer ponto na célula projetada até sua borda aberta e recusa as demais células. Sem mira explícita, `requested` recebe a célula projetada. Um ponteiro distante descartado pelo WorkIntent continua representando sua célula original e pode resultar em `accepted == false`. Ao norte, a projeção de 33,15 pixels pode alcançar duas linhas acima quando o pé está junto ao início da linha. Nessa posição, uma mira descartada que ainda indique a célula projetada é aceita, conforme o candidato.

O retorno vazio indica intenção inválida, ferramenta ou tier fora do domínio, ou coordenada fora da grade. Após o resultado aceito, o jogo consulta ocupação e linha de visão e revalida o contexto do golpe. A célula se mantém inteira para consultar qualquer reserva 1×1, 2×1, 1×2 ou 2×2. A seleção usa apenas a intenção e as coordenadas, enquanto os efeitos e a visibilidade gráfica continuam na apresentação.

## Origem das projeções

Sudeste mantém o ponto escalar de `mining_head_cell_se02.gd`. Sul mantém o de `review_main_head_cell_s01.gd`. Sudoeste vem de `mining_sw_fixed_contact01.gd`. As três faixas leste e o deslocamento oeste vêm das respectivas cenas privadas `review_main_mining_joint_lateral_east_lanes01.gd` e `review_main_mining_joint_lateral_west_grounded01.gd`. Norte usa a referência de `review_main_mining_joint_north_lean01.gd`. Nordeste e noroeste vêm das projeções publicadas lidas por `review_main_mining_joint_north_published01.gd`. A rotina escalar é compartilhada com `mining_authored_cell01.gd`.

## Reprodução

`tests/test_mining_cell_selector.gd` compara o módulo ao resultado de `mining_head_cell_snapshot` do controlador privado com os quatro materiais. Exercita posições fracionárias em tiles positivos e negativos, limites das três faixas de leste, ausência de mira, mira sobre a célula alcançada, a célula do ator e uma distante. A prova também verifica as bordas abertas e o reaproveitamento de uma posição explícita congelada mesmo depois de mover o ponteiro.

```powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/run_joint_all_tiers01.py" --godot $godot --output test-results/e1_cell_selector_prepare --prepare-only
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_cell_selector.gd --mode headless --timeout 90 --output res://test-results/e1_mining_cell_selector_repro
```

Execute na pasta do projeto com `$godot` apontando para o executável de console. `report01.json` registra a contagem e as assinaturas. A comparação usa a projeção privada já carregada como referência e verifica o módulo em separado do fluxo de admissão, dano e efeitos.
