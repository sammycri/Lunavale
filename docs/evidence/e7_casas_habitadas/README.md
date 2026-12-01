# Casas habitadas · Amélia, Ema, Iara e Nara

Nas visitas anteriores, a cama a oeste, a bancada a leste e o tapete logo abaixo da cama se repetiam nas casas de Amélia e Ema. O caminho principal chegava ao mesmo vazio central nas duas plantas. Iara e Nara já tinham uma sala comum ligada a dois quartos, com móveis de usos diferentes. A janela continuava com céu claro nas três casas depois das 20h. [Visitas anteriores](../e7_bl065_066_casas/README.md)

## Composição e uso

| Casa | O que aparece no percurso |
| --- | --- |
| Amélia | O tapete contínuo reúne o aparador de fólios e a cadeira à bancada de encadernação no norte. O móvel de entrada fica perto da chegada e a cama recua para o canto sudeste. À noite, o ponto de luz está junto ao aparador e a janela perde o céu claro. [Comparativo](amelia-dia-noite.png) |
| Ema | O baú de mantas, a bancada e a cadeira ocupam um eixo comprido junto à parede oeste. O tecido do piso segue esse eixo. A cama está no nordeste e o lavatório tem uma esteira própria ao lado da entrada. A luminária da costura muda com a hora. [Comparativo](ema-dia-noite.png) |
| Iara e Nara | Da porta, a sala comum conduz à mesa e aos acessos dos dois quartos. A iluminação noturna parte do aparador da sala e do armário de Iara. Os postos de descanso permanecem nos quartos de cada irmã. [Comparativo](irmas-dia-noite.png) |

Nos comparativos, a coluna esquerda é a versão anterior e a direita mostra a revisão. Dia na primeira linha e noite na segunda. As capturas mostram as visitas normais em 960 × 540, com o herói na mesma faixa central da sala. [Posições, câmera e horários antes](visitas-antes.json) · [Posições, câmera e horários depois](visitas-depois.json)

## Circulação e rotinas

O teste abre **Nova história** na distribuição e posiciona a partida em cada exterior. A entrada acontece a pé pela soleira. O roteiro visita a bancada e a área de descanso nas casas individuais. Na casa das irmãs, atravessa a sala e alcança o quarto de cada uma. O jogo grava e recarrega dentro de cada casa antes da saída a pé. Ao anoitecer, o piso, as janelas e as luzes reagem enquanto o jogador continua dentro do mesmo ambiente. [Roteiro da visita](../../../tests/test_e7_inhabited_houses.gd)

As rotinas de Amélia e Ema passam a usar o ponto livre ao lado da cama nas novas composições. As três casas mantêm as soleiras de entrada, os contornos das salas e os destinos de retorno da campanha. Passaram a auditoria de 29 interiores e 5.712 destinos de 24 moradores e as rotas direcionadas de Amélia, Ema e das irmãs. As quatro rotinas percorreram as ligações entre moradia e postos de trabalho. A visita de Ema conferiu ainda o marco para acessar a Casa das Marés e a adoção de Lume. [Rotas da E3](../../../tests/test_e3_exteriors.gd)

## Código dos interiores

[Casa de Amélia](../../../scripts/e3_amelia_home.gd) · [Casa de Ema](../../../scripts/e3_ema_home.gd) · [Casa de Iara e Nara](../../../scripts/e3_lake_sisters_home.gd) · [Luz pelo relógio da partida](../../../scripts/e3_shop_interiors.gd)
