# Projeção sul da picareta com apoio fixo

O [diagnóstico anterior](../e1_mining_s_sw_shared_20261112/README.md) mostrou que as duas pedras pareciam receber contato no gesto livre. Repetimos a pose e o raster do aço em 12 posições observadas. As 113 rotações e translações testadas que mantiveram as mãos fixas e as duas pegas dentro da tolerância falharam em alguma posição. A revisão move as duas palmas e a picareta juntas, com a camada do corpo no mesmo apoio. [Busca das poses](projection_replay01.json)

A primeira pose fechou as três posições centrais nos dois tamanhos. Uma prova de sensibilidade deslocou as mesmas posições lateralmente, dentro da coluna da célula, e encontrou quatro desencontros. O sucessor mantém a picareta rígida, gira o conjunto 14° no quadro de impacto e acrescenta 1 px à descida das palmas e da ferramenta quando o golpe já tem minério admitido. A mesma decisão alimenta a composição, a ordenação e o efeito. O contrato de seleção, o alcance, a posição dos pés, o relógio, o dano e a energia usam a autoridade anterior.

A segunda candidata passou em 54 gestos com picareta inicial, nas três faixas por tamanho e a 30, 60 e 144 Hz. Os 36 acertos produziram uma marca com o aço na pedra e custo de 4. Os 18 gestos livres ficaram sem toque, marca ou custo. As duas faixas de ±3 px, reservadas para um reteste por input, passaram mais 36 gestos nas mesmas taxas e nos dois tamanhos. A captura de seis ciclos na faixa de +4 px confirmou 186 quadros. A análise de projeção mediu erro máximo de 1,20 px entre palmas e cabo. A revisão mostra um salto ainda visível entre a última preparação alta e o impacto. Ele pede uma pose intermediária e avaliação junto das outras direções antes de promover o conjunto. [Recibo](receipt01.json) · [Ciclo 1×1](ciclo_south_1x1_lane+4_v2_2x.gif) · [Ciclo 2×2](ciclo_south_2x2_lane+4_v2_2x.gif)

## Reprodução

Prepare as dependências dos [pilotos sul e sudoeste](../e1_mining_s_sw_shared_20261112/README.md). Use a versão assinada da Mina da Aurora, o executável do Godot da bancada e saídas inéditas.

~~~powershell
$work = 'docs/evidence/e1_mining_s_contact_20261112'
python -B "$work/replay_south_projection01.py"
python -B "$work/run_south_forward01.py" --godot $godot --output res://test-results/sul_novo --admitted
python -B "$work/run_south_forward01.py" --godot $godot --output res://test-results/sul_grafico_novo --admitted --lane=4 --gpu --cycle
~~~
