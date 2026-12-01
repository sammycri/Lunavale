# Alcance oeste no cobre autoral 2×2

A bancada reproduziu os cinco vãos da célula (18, 20). O maior tinha 8,06 px de separação com 54 pixels de aço visíveis. O ajuste mantém o cabo e a cabeça rígidos, com rotação em torno da mão dominante e translação inteira. O antebraço, o punho e as duas palmas recebem recortes próprios. A busca preservou o pé, o relógio, o pivô do raster, a célula e a silhueta da pedra. O ponto de contato físico e a referência usada para ordená-lo ficam dentro da célula admitida. [Varredura anterior](../../continuous01/joint03/README.md) · [Prévia a 2×](oeste_alcances_2x.png)

| Faixa e passo | Vão | Translação | Giro | Nova marca |
|---|---:|---:|---:|---:|
| 0 / 11 | 2,83 px | (−3, +2) | 0° | (603, 662,5) |
| +7 / 11 | 8,06 px | (−6, +5) | +16° | (596, 653,5) |
| +7 / 12 | 7,07 px | (−5, +4) | +8° | (597, 655,5) |
| +7 / 13 | 5,10 px | (−4, +2) | +8° | (596, 653,5) |
| +7 / 14 | 4,12 px | (−3, +2) | +8° | (596, 653,5) |

A rotação reduz a distância necessária para os quatro acertos próximos da parte superior do contorno. No caso de 8,06 px, só transladar exigiria (−5,+7). O piloto usa (−6,+5) com +16°. Cada pose tem quatro registros do pivô, conforme as combinações de arredondamento da origem do corpo e do cabo. A prova do atlas conferiu que cada encaixe da mão cai sobre pele, com pelo menos quatro pixels de pele na vizinhança e 14 pixels de sobreposição do punho com o antebraço na área imediata. [Busca rígida](west_grip_search01.json) · [Atlas e pinos](west_impact_grips01.json)

A candidata deixa a regra W05 decidir primeiro. Só tenta um recorte novo quando o golpe já foi admitido no cobre autoral 2×2 e a apresentação W05 ainda deixa um vão. O ensaio usa as quatro primeiras poses próximas do topo no trecho dos primeiros 12 px da célula selecionada. A pose curta cobre a aproximação central. Todas as poses exigem contato pela borda ou pela superfície na célula congelada. O controle W05 antes sem marca, nos pés (627,3494; 656,0878), também recebe o alcance curto. Ele já era um golpe admitido na mesma célula e o recorte de encaixe vizinho preserva as duas pegas. Os outros três controles mantêm os deslocamentos W05 e a marca original.

## Prova por teclado

Vinte sessões repetiram os cinco golpes nas quatro picaretas. Cada sessão percorreu 51 posições e manteve 33 gestos livres, 18 admissões e os 13 contatos anteriores. Os cinco novos contatos chegaram ao K2 a +10 aos 140 ms, sem antecipar sobreposição na preparação. As transações mantiveram um callback e 4 de energia. A inicial reduziu o depósito de 2 a 1 HP. As melhorias quebraram a reserva e entregaram um cobre e 8 XP.

Quatro sessões adicionais repetiram o 1×1 autoral nas quatro picaretas. Uma repetiu o 2×2 com arte de controle na inicial. Nelas, o leitor novo preservou integralmente as poses observadas, os 18 contatos e os 33 gestos livres de cada sessão. As cópias privadas conservaram o Main normal e o ponteiro instalado. [Recibo das 25 sessões](native_west_reach01.json) · [Relatórios e fontes exatas](native_west_reach01.zip)

O piloto atua durante o K2, de 140 a 180 ms. O novo recorte volta à pose W05 de recolhimento aos 180 ms. Na extensão maior, essa troca desloca a palma dominante cerca de 9,9 px. A próxima prova deve manter o alongamento no primeiro K3, soltá-lo progressivamente e preservar as duas pegas na volta. A prévia atual é estática e a prova nativa ocorreu sem janela. O piloto continua fora da publicação.

## Reprodução

Use o executável Godot console e saídas novas na pasta principal.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west_gap04/continuous01'
python -B "$work/audit_west_reach01.py"
python -B "$work/build_west_grips01.py"
python -B "$work/run_west_reach01.py" --godot $godot --output test-results/e1_w_reach_review01
python -B "$work/run_west_reach01.py" --godot $godot --output test-results/e1_w_reach_review_small01 --control authored_1x1
python -B "$work/run_west_reach01.py" --godot $godot --output test-results/e1_w_reach_review_old01 --control control_2x2 --tiers starter
python -B "$work/archive_west_reach01.py" test-results/e1_w_reach_review01 test-results/e1_w_reach_review_small01 test-results/e1_w_reach_review_old01
~~~
