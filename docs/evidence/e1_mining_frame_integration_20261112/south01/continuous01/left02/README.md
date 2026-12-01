# Alcance sul na célula esquerda do cobre 2×2

O gesto desloca picareta e palmas juntas, 4 px à direita e 3 px para baixo no impacto. A soma com o deslocamento já presente no atlas fica em (−1, −2) px. Cabeça, tronco, pés e proporções da ferramenta mantêm os recortes originais. A ponte começa a translação aos 164 ms, chega ao contato aos 190 ms e conserva a pose até 230 ms. O retorno usa (+1, +1) px e encerra a rampa aos 290 ms.

Nos 15 pontos da célula (17, 20) e nos quatro níveis, o aço visível fechou o contato. A borda de trabalho e o ponto de contato ficaram dentro da mesma célula em 60/60 casos. O menor ajuste rígido comum tem comprimento 5 px. As variantes (+3, +4) e (+4, +3) fecharam os mesmos 60 casos, e a segunda foi escolhida para ensaiar uma pose cujo alcance para baixo é menor. Os 15 pontos voltaram a apresentar vão com o ajuste desativado.

| Fase | Quadros modificados comparados | Mínimo de sobreposição das duas palmas com o corpo |
| --- | ---: | ---: |
| Ponte de 164 a 189 ms | 1.320 | 24 / 28 px |
| Impacto de 190 ms | 60 | 12 / 8 px |
| Recolhimento a partir de 230 ms | 180 | 7 / 6 px |

As palmas e o cabo receberam a mesma translação em todos os quadros. Nenhuma palma ficou isolada. A composição de impacto preservou pelo menos 2 e 1 pixels de pele da ligação com o corpo. Nenhum quadro da ponte adicionou um pré-toque visível à rocha, incluindo aresta e vértice.

## Condições da proposta

Conservar a seleção lógica e os dois caminhos já validados. Considerar esse alcance extra apenas para a coluna esquerda da reserva autoral assinada de cobre 2×2, depois de o gesto original e o recorte existente falharem por vão. Fixar o alcance no momento em que o golpe captura o alvo. Aceitar o ajuste quando o aço visível toca a pedra e a borda de trabalho e o ponto de contato confirmado pertencem à célula capturada. O gesto livre e a coluna direita ficam fora dessa proposta.

A bancada reproduziu os comandos de desenho em CPU com as texturas assinadas, pés e célula do [laudo anterior](../receipt01.json). A forma está na [prévia de teste](sul_esquerda_2x.png). O laudo de raster registra a proposta anterior à integração. [Pontos de contato e pinos](receipt01.json)

A [integração por teclado](native01/receipt01.json) passou nas duas posições extremas da faixa, nos quatro níveis. Os 16 gestos conservaram o alvo, o custo de 4, o HP e a recompensa esperada, e as oito sessões retomaram o piso por Continuar. A picareta inicial e a lunar passaram a [revisão gráfica na mina](native01/sul_esquerda_mina_2x.png), com 124 quadros nativos verificados. O [arquivo](native01/native_south_left02.zip) conserva os pinos e relatórios. A varredura de todas as posições no controlador segue junto da célula direita.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/south01/continuous01/left02'
python -B "$work/probe_left02.py" > test-results/e1_south_left02_contact_candidates.json
python -B "$work/probe_motion02.py" > test-results/e1_south_left02_motion.json
python -B "$work/preview_left02.py"
~~~
