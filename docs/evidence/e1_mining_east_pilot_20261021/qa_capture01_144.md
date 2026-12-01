# Parecer visual da captura 01 em 144 Hz

21/10/2026. BL-011.05. Revisão independente de movimento por `/root/mining_motion_design`. Este registro documenta a captura 01; não substitui o backlog nem promove o piloto à animação normal do jogo.

## Escopo examinado

Foram inspecionadas visualmente, em ordem, todas as 12 pranchas `*144hz*page00..03.png` de [capture_review01](capture_review01/manifest.json): 211 quadros de `empty_144hz`, 211 de `ore_144hz` e 211 de `ore_144hz_offset_minus4`, totalizando **633 quadros**. Cada caso contém dois ciclos completos e idle antes, entre e depois deles. Os recortes fixos de 96×100 pixels são apresentados em 1×, sem tracking, resize ou retiming; as anotações ficam fora do recorte. O [timeline](capture_review01/timeline.json) foi consultado para conferir os timestamps e a identidade das poses exibidas.

## Parecer

**Não foi observado bloqueador visual concreto nas três sequências de 144 Hz.** A carga alta, o avanço, o contato e o assentamento são distintos. E3 apresenta joelho/bota levantados e mudança de atuação corporal. As mãos mantêm a ferramenta durante os holds; nos pixels visíveis não se observou separação evidente da pega, passagem da ferramenta pela face, lampejo de camada ou teleporte do personagem. O deslocamento de aproximação precede os golpes; durante cada ação o apoio global permanece estável.

A sobreposição com a pedra mantém leitura estável tanto em `nosplit` quanto no caso `offset−4/split`. Não foi observada troca arbitrária da profundidade durante os holds. Esta conclusão se limita à composição visível capturada, sem substituir as verificações funcionais de partição, dano ou alvo.

E4 aproxima o idle, usa a mão secundária livre e encerra sem wrap. Os dois ciclos têm a mesma seleção de poses nos três casos:

| Ciclo | E0 | E1 | E2 | E3 | E4 | Idle seguinte |
| --- | --- | --- | --- | --- | --- | --- |
| Primeiro | f29 / 201 ms | f44 / 306 ms | f50 / 347 ms | f55 / 382 ms | f87 / 604 ms | f98 / 681 ms |
| Segundo | f113 / 785 ms | f128 / 889 ms | f134 / 931 ms | f139 / 965 ms | f171 / 1188 ms | f182 / 1264 ms |

Os tempos acima são instantes globais de simulação arredondados da captura, não novas durações nominais do golpe.

## Acabamento e limites

E3 permanece imóvel por 32 amostras, aproximadamente 222 ms, em f55–86 e f139–170. E1→E2 e E3→E4 têm mudanças grandes entre desenhos. Isso corresponde aos cinco holds previstos, mas a animação mantém essa cadência marcada; não houve prova de movimento intermediado.

**Não foi assistido um vídeo.** A revisão cobriu integralmente a sequência de quadros e seus timestamps. Ela sustenta coerência de poses, apoio, pegas visíveis e composição, mas não certifica sozinha a fluidez percebida em reprodução contínua nem detalhes subpixel das pegas em 1×.

A coordenação informou posteriormente que a revisão de 30/60 Hz identificou atraso de um update nos limites de 100/400 ms por precisão de ponto flutuante. Informou também correção com tolerância de no máximo 1 ns e resultados independentes de 1921/264/0 e Main 2839/0. Esses resultados não foram executados por este revisor e **não são resultados desta captura 01**. A captura 02 permanece uma evidência distinta, a ser rechecada conforme o impacto da correção. Em 144 Hz, os limites de 100/400 ms não coincidem com ticks inteiros; a expectativa de seleção igual ainda depende dessa rechecagem.

Nenhuma geração, edição de PNG ou execução/alteração do motor foi realizada para este parecer.
