# Nordeste da picareta com preparação e profundidade

O pacote exporta os quatro níveis do nordeste do controlador conjunto. A duração permanece em 475 ms, com contato em 140 ms e chaves em 0, 100, 140, 180 e 400 ms. As classes da bancada entram no gerador offline. O perfil final leva os caminhos de textura e os dados para o futuro consumidor de produção.

## Pose e contato

`tiers[material].common_frames` guarda cinco quadros, e `free_windup` substitui K0/K1 no gesto livre. Os dois corpos compactos usam os mesmos pixels do controlador conjunto. A origem da picareta vem do offset pré-arredondamento do quadro-base e recebe `[3,9]` ou `[0,11]` depois de arredondar. O atlas continua específico do material equipado. O gerador conferiu as palmas e preservou os pixels das 21 linhas inferiores do corpo.

`selection.semantic_offset` é o vetor de trabalho anterior ao arredondamento. Some-o à posição do personagem em precisão escalar e aplique `floor` por eixo para identificar a célula. A seleção de ocupante e a linha de visão continuam no gameplay. A receita distingue os valores capturados da consulta atual de profundidade.

- Congele sequência, célula, ramo, tamanho da reserva, ID e posição do alvo. A extensão usa 0 no admitido 1×1. No admitido 2×2, use a largura da reserva em pixels e calcule `(feet.x - resource_position.x) / footprint_width`. A componente x vai de +4 a 0 com `1 - smoothstep(0.08,0.14,fração)`, e a componente y é −3. O ramo livre usa `[0,2]` fora das duas chaves de preparação.
- Aplique a rampa de 100 a 140 ms, mantenha o deslocamento até 180 ms e volte a zero em 246 ms. O deslocamento inteiro ocorre depois da projeção. Quando diferente de zero, `body_variants_by_key[key].shifts["x,y"]` fornece a região de corpo de 64×60, com `destination_post_snap` relativo ao corpo arredondado. A ferramenta recebe a mesma translação. Os pés conservam seu registro.
- No contato K2 do golpe admitido 2×2, eleve somente o segmento de cabeça identificado por `head_at_base_depth`. A profundidade muda de −10 para +10 quando o mesmo ID e a mesma posição continuam no mundo, a reserva está presente, sua geometria é válida e `sort_y` está estritamente à frente dos pés. Ordene de novo os comandos e passe a cabeça para a frente da reserva na partição. Para o observador, use a profundidade do segmento efetivamente desenhado. Quando a pedra quebra, mantenha o deslocamento e volte a cabeça para −10. O outro segmento e o corpo mantêm a profundidade.

## Prova

A bancada recortou as funções dos dois controladores privados por SHA-256 e as confrontou com a receita em dados. Foram 7.200 comparações de pose em 20 tempos e nove posições, com nove frações de aproximação e dez estados de alvo. A preparação livre teve 252 comparações. Os 34 recortes de corpo coincidiram em 102.492 pixels RGBA com os comandos de linha originais.

Das 1.080 provas K2, as 108 de alvo 2×2 vivo à frente elevaram só a cabeça. As outras 972 mantiveram profundidade −10, incluindo as 108 de alvo depletado. A mesma projeção de alcance foi reproduzida com a pedra intacta e depletada. O ensaio inclui reserva 1×1, alvo ausente, deslocado, com ID diferente, geometria inválida, no plano dos pés e atrás do personagem. A prova é do compositor e do contrato de profundidade. O percurso na cena normal ainda precisa verificar entrada, persistência e efeito após integrar o leitor.

- [Perfil e regras](samples/northeast_variants01.json) · [Recibo](samples/report01.json)
- [Os cinco PNGs candidatos](../../../../../../assets/art/action_v6/mining_frame_family_candidate01/northeast)

Da raiz do projeto, materialize as fontes assinadas do [controlador conjunto](../README.md) se necessário. Use uma pasta nova para a execução.

```powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/run_joint_all_tiers01.py" --godot $godot --output test-results/mining_pose_prepare --prepare-only
python -B "$work/pose_export04/run_northeast_export01.py" --godot $godot --output test-results/mining_pose_northeast_new
```
