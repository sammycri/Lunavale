# Exportação offline de poses de mineração

O exportador lê fontes assinadas do controlador privado e grava um perfil v4 somente de dados. A amostra cobre sul, sudeste e sudoeste, quatro níveis e os ramos livre e admitido. O perfil leva o status `pending` e preserva o relógio de gameplay de 475 ms, com contato em 190 ms nas três vistas. A ponte sul aparece em 164 ms e o sudoeste conserva as oito chaves visuais.

O Godot refez 1.368 preparações dos compositores assinados e comparou 4.824 comandos com a reconstrução a partir dos dados exportados. São 152 quadros, 34 texturas e nove posições do personagem. As posições incluem valores inteiros, fracionários positivos e negativos e dois exemplos na mina. O exportador conferiu a máscara metálica dos quatro níveis com o comando admitido no marco de contato em cada vista. A comparação de projeção preserva a posição rasterizada de corpo e arma e o ponto de contato com tolerância de ponto flutuante. Ela não mede uma nova rota de gameplay nem substitui o aceite visual.

- [Perfil combinado](samples/southern03/profile_southern01.json) · [máscaras metálicas](samples/southern03/contact_heads01.json) · [recibo](samples/southern03/report01.json)
- [Perfil sudoeste isolado](samples/sw02/profile_southwest01.json) · [máscaras metálicas](samples/sw02/contact_heads01.json) · [recibo](samples/sw02/report01.json)

## Projeção dos comandos

Cada `directions[view]` contém `contact_ms` e `tiers`. As chaves `starter`, `copper`, `iron` e `lunar` contêm `free` e `admitted`. Cada lista tem os quadros ordenados por `start_ms`, começando em zero. `textures` indexa o PNG por caminho e inclui SHA-256 de arquivo, SHA-256 canônico de pixels e dimensões.

- O corpo calcula a posição como `round(feet + destination.xy) + destination_post_snap`. Usa `destination.wh` como tamanho já arredondado.
- A ferramenta calcula a origem como `round(feet + origin) + origin_post_snap`. Seu `destination` permanece no espaço local. `rotation` e `factor` conservam a transformação do compositor.
- As translações pós-arredondamento têm valor zero quando ausentes. Esse passo preserva a semântica em valores a meia unidade do zero.
- `working_edge` mede o deslocamento em coordenadas de mundo em relação à origem final do primeiro comando da ferramenta. O valor é nulo quando ela está oculta.
- `contact_heads01.json` é ligado pelo SHA-256 do perfil. Em `directions[view].tiers[material]`, `expected_depth` identifica a camada do metal. O objeto `head` fornece a definição exata para o observador. O consumidor converte os três retângulos de arrays para `Rect2` e os valores `metal_rgba32` para inteiros.

## Fontes e reprodução

O sudoeste usa `mining_sw8_source02.pose` fora do contato. Em 190 ms usa `mining_sw_fixed_contact01.pose`, o deslocamento pós-projeção do controlador conjunto e a troca assinada de atlas. Sul usa `mining_s_materials_source01.pose` e a ponte `mining_south_bridge_layer01.pose_for_elapsed`, com a inclinação no contato. Sudeste usa `mining_se_materials_source01.pose` e `mining_se_fixed_contact06.pose` no contato, com a inclinação própria do gesto livre. O código usado para extrair os dados fica na bancada. O perfil contém apenas caminhos em `assets/art`, incluindo as duas camadas da ponte sul copiadas byte a byte para a área candidata.

Na raiz do projeto, use o executável de console do Godot. Se a bancada privada ainda não foi materializada, execute a preparação do controlador antes da exportação. Use uma pasta nova para cada execução.

```powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/run_joint_all_tiers01.py" --godot $godot --output test-results/mining_pose_prepare --prepare-only
python -B "$work/pose_export01/run_pose_export01.py" --godot $godot --scope southern --output test-results/mining_pose_southern_new
```

O ensaio `--scope southwest` gera o perfil de uma vista. O conjunto 8×4 ainda requer as cinco vistas restantes. Leste e oeste pedem regras explícitas para a posição na faixa. Nordeste e noroeste pedem projeção declarada por quadro, tamanho da reserva e fase. Para o norte, separe o preparo livre das poses de contato e valide a projeção nas posições fracionárias. A geometria mineral, a seleção e o efeito ainda requerem prova pelo `Main` base antes da ativação do perfil completo.
