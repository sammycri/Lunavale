# BL-007.08 — ferro e cristal 1×1 nas cinco vistas restantes

O teste usa a mesma família candidata da campanha de `01e4dbc9` com o [manifesto pendente](../fixture_surfaces01.json). O jogo abre pelo título em um save descartável e gera normalmente os depósitos e a colisão dos pisos 5, 8 e 9. Para cada postura, a bancada usa uma chegada controlada e caminha os 1,5 px finais com eventos de teclado, confirma a célula selecionada e inicia o golpe com Espaço. Os quatro níveis são parâmetros da bancada. As compras reais foram verificadas na [campanha candidata](../README.md).

Foram ensaiadas S, SE, SW, NW e NE em três faixas laterais, −7, 0 e +7 px em relação ao eixo da projeção, com os quatro níveis. Para cada minério houve 60 gestos admitidos e 60 livres em células vazias. O cristal cobriu NE/−7 no piso 8 e NE/0 e +7 em um depósito natural do piso 9. O laudo arquiva a tentativa do piso 8 sem posição alcançada nessas últimas duas faixas.

| Caso | Ferro | Cristal |
| --- | ---: | ---: |
| K2 com testemunho, sobre 60 gestos admitidos por minério | 56 | 56 |
| S/+7 com vão de 1 px, nos quatro níveis | 4 | 4 |
| Gesto livre completado sem marca, dano, custo ou recompensa | 60 | 60 |
| Preparação NW/−7 e NW/0 com sobreposição visível do cabo ou contorno de cabo | 8 | 8 |
| Preparação NE/+7 com sobreposição de aço colorido confirmado | 4 | 0 |

## Sul

Ferro, piso 5, célula (15,14), pés (482,125; 440,375). Em K2/190 ms o aço de profundidade +10 e o minério estão separados por 1 px. Os pixels mais próximos são (485,453) no aço e (487,454) na superfície. A composição usa equipamento dividido com a mesma origem (474,436) em −10 e +10, corpo em (455,390), palmas em (450,385), rotação 2,276997 rad, escala 0,839286 e nenhum recorte de contato. As posturas 0 e −7 tocam com a mesma geometria e tempos.

Cristal, piso 8, célula (22,23), pés (706,125; 728,375). K2/190 ms também tem vão de 1 px em +7, entre (710,739) e (711,741), com profundidade +10 e composição dividida. As faixas central e −7 tocam no depósito (9,20) no mesmo piso. Os [registros completos do sul](south_focal01.json) incluem todas as origens, retângulos, profundidades, fontes, escala e rotação.

## Preparação e gesto livre

O observador rastreou a sobreposição visível do recorte de equipamento e guardou a cor e a coordenada do pixel na textura. Em NW a contagem só alcança madeira `8b5b34` ou seu contorno `242a2a`, entre 5 e 7 px acima da empunhadura. Isso também explica o único pixel de ferramenta em NW livre no ferro, faixa −7, em K1/100 ms. Os recortes em S e SW livres registraram alguns pixels cobertos pela pedra, sem sobreposição visível.

O ferro NE/+7, piso 5, célula (15,14), pés (472,875; 487,25), já tem dois pixels do contorno da cabeça em K0 e três pixels internos da cabeça em K1/100 ms, além dos pixels de contorno. Os três pixels internos trocam de cor com cada material da picareta. Em K1 eles são (7,−21), (7,−19) e (8,−20) em relação à empunhadura, na camada −10 e visíveis. O cristal NE/+7 do piso 9 tem um pixel visível de contorno em K1 na coordenada (10,−17) da cabeça, também em −10. Os dois K2 tocam.

O teste dos casos admitidos cancela antes da transação, preservando o depósito. A prova dos 60 casos livres por minério executa o relógio até o repouso. Os vãos foram medidos no raster nativo dos comandos do Main. Nenhuma captura gráfica ou revisão humana faz parte desta rodada. O pacote e os três materiais seguem pendentes.

- [Resumo e casos com anomalia](receipt_angles01.json)
- [Prova nativa completa](native_angles01.zip), 83418 bytes, SHA-256 `519160e5d1d6d18152fbb624512783be25233ec513b4c7601ae180e4dbf4cf3d`

## Repetição do ajuste sul

O controlador testa deslocamentos curtos após congelar a célula. Na faixa +7, o ferro usa (+1,+1) px e o cristal (+1,0) px. O cabo, o aço e as palmas se movem juntos, com os pés, a rotação e o corpo preservados. A correção entra no impacto e sai durante o recolhimento. O teste original de contato continua decidindo a marca na célula selecionada.

A repetição em 248 amostras corrigiu os oito vãos nos quatro níveis. Os demais testemunhos, as posições dos pés, as células e os registros de sobreposição antes do impacto coincidiram com a bancada anterior. Os 120 gestos livres continuaram sem transação. Em janela, a inicial deixou o ferro e o cristal com 2 HP. A lunar quebrou cada depósito com um débito de 4, uma marca e uma recompensa. A revisão conferiu 36 quadros com foco, incluindo o contato com os dois depósitos ainda visíveis. A regressão com cobre preservou os 256 gestos e 128 marcas. [Recibo sul](south_recheck02/receipt01.json) · [Prancha](south_recheck02/sul_ferro_cristal_2x.png) · [Regressão cobre](../../follow02/south_material_recheck01/receipt01.json)

O pré-toque nordeste de ferro e cristal continua em revisão de preparação. A tentativa de reutilizar a pose livre aumentou a sobreposição e foi retida. [Diagnóstico nordeste](northeast_windup01/README.md)

A [caminhada por depósitos 1×1](corridors01/README.md) cobriu 384 rotas e encontrou 412 vãos visíveis no quadro de impacto, incluindo 64 na faixa leste +7. A [preparação noroeste de ferro e cristal](northwest_shaft01/README.md) confirmou a projeção do cabo com a cabeça separada até o K2. O [primeiro piloto de punho nordeste](northeast_windup01/wrist_pilot01/README.md) eliminou o pré-toque focal e ficou retido pelo salto da ponta até o impacto. O [sucessor com quadro intermediário](northeast_windup01/wrist_bridge02/README.md) passou nas amostras focais e em janela. Segue para integração candidata.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01'
python -B "$work/run_south_recheck01.py" --godot $godot --output test-results/sul_novo
python -B "$work/run_south_recheck01.py" --godot $godot --output test-results/sul_lunar_novo --gpu
python -B "$work/run_south_recheck01.py" --godot $godot --output test-results/sul_inicial_novo --gpu --paid-tier 0
python -B "$work/archive_south_recheck01.py" test-results/sul_novo test-results/sul_lunar_novo test-results/sul_inicial_novo test-results/sul_laudo_novo
~~~

