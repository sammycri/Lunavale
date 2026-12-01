# Variantes noroeste da picareta

Este pacote reúne os dados de noroeste dos quatro níveis em cinco quadros. Mantém o relógio de 475 ms e o contato de 140 ms. O seletor normal continua usando seu catálogo vigente.

## Entrada congelada e preparação

- O ponto semântico deriva do texel metálico `[110.5,14.5]` do rig aceito. Some `selection.semantic_offset` à posição do pé em precisão escalar e aplique `floor` por eixo antes de converter para `Vector2`. Essa projeção é fixa por vista. A célula inteira, seu ocupante e a linha de visão continuam sob autoridade do jogo.
- No início do golpe, congele sequência, célula, ramo, tamanho da reserva, ID do alvo, deslocamento e ângulo. O golpe admitido exige a mesma célula alcançada pela projeção. A linha local `fposmod(head.y,32)` controla uma progressão de 19,5 a 28,6 px. O tamanho 1×1 multiplica a progressão por 0,72. O tamanho 2×2 usa a progressão inteira. Outros tamanhos ficam fora do escopo validado. O plano continua durante o recolhimento se a pedra quebrar.
- O ramo admitido usa a rampa de 100 a 140 ms, mantém o ajuste até 180 ms e recolhe até 246 ms. O ramo livre avança na rampa de 100 a 140 ms, mantém a projeção até 400 ms e volta ao apoio até 450 ms. A rotação pedida da última pose livre é 42°, inclusive depois de o deslocamento horizontal voltar a zero.
- Depois de arredondar a posição de corpo e ferramenta, ajuste a rotação pelo menor recuo inteiro necessário, em passos de 1°, até as mãos caberem na tolerância de 2 px. A segunda mão conta nos quadros que a usam. `tiers[material].frames[key]` guarda os pontos de pegada já projetados no corpo e o vetor nativo da pegada secundária na ferramenta. Rode a ponta de trabalho com a mesma rotação final do atlas e aplique o deslocamento congelado após o arredondamento.

## Camadas e contato

`body_variants_by_key[key]["x,y"]` substitui o comando de corpo quando o deslocamento é diferente de zero. O destino é a posição arredondada do corpo mais `destination_post_snap`, com tamanho igual ao retângulo-fonte 64×60. A variante conserva a profundidade do corpo. A textura reúne as mesmas linhas do compositor privado já rasterizadas em escala de jogo. A ferramenta permanece nos segmentos rígidos originais e recebe a mesma translação do corpo superior. Com deslocamento zero, mantenha o comando de corpo original.

`head_at_base_rotation` conserva o atlas, a região metálica, os segmentos e a profundidade de cada nível. No contato admitido, passe ao observador a rotação real do segmento após a conferência das mãos. O ponto de efeito e a partição de profundidade continuam dependentes da pedra que o jogo confirmou. O observador não participa da seleção nem do dano.

## Prova e reprodução

- 50 variantes de corpo em quatro atlas. O extrator comparou 150.660 amostras RGBA com as linhas do compositor privado. A comparação usa a mesma origem e amostragem de centro de pixel dos comandos de produção.
- 49.440 comparações de segmentos rígidos e ponta de trabalho passaram nos quatro níveis. O ensaio percorreu as linhas de seleção de 0 a 32 px em passos de 1/8 px nos dois tamanhos, com 24 tempos e posições alternadas entre nove pontos inteiros ou fracionários. O gesto livre também percorreu os 24 tempos. Foram 46 planos distintos. Em 448 comparações de segmento, a rotação pedida precisou recuar para preservar a segunda mão.
- [Dados do noroeste](samples/northwest_variants01.json) · [Recibo](samples/report01.json)

Da raiz do projeto, materialize as fontes assinadas do [controlador conjunto](../README.md) se necessário. Execute em uma pasta de resultados nova. O gerador recorta as funções puras do controlador privado após validar seu SHA-256. A receita e os atlas finais são consumíveis sem esse controlador.

```powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/run_joint_all_tiers01.py" --godot $godot --output test-results/mining_pose_prepare --prepare-only
python -B "$work/pose_export03/run_northwest_export01.py" --godot $godot --output test-results/mining_pose_northwest_new
```

## Nordeste

O nordeste precisa de uma exportação própria. O controlador gera dois corpos compactos no início do jogo de revisão e calcula a origem da arma a partir de uma projeção que já passou por arredondamento. Em aproximação admitida de 2×2, a extensão horizontal também lê `(feet.x - resource_position.x) / footprint_width` com transição de 0,08 a 0,14. A profundidade da cabeça depende de o alvo da ação continuar presente, da mesma posição e da superfície à frente do jogador no contato. O próximo pacote precisa materializar os dois corpos, exportar os deslocamentos e conservar essa condição de oclusão. A regra de congelamento do noroeste não cobre essa condição do nordeste. [Preparação livre](../../../../e1_mining_published_four_20261111/northeast_shared01/fix01/visual01/windup02/README.md)
