# Uma T1 real entre C1 e G0 — proposta anatômica

**Proponho uma única ponte corporal própria, sem pintura nesta etapa.** Core C1 literal, raízes das mangas comuns a C1/G0 literais e duas cadeias articuladas até as metas P `(29,38)` / S `(37,36)`. Nenhum socket de C1 ou G0 será trocado para representar T1.

## Atuação e apoio

C1 já fornece tronco inclinado, quadril/joelhos e solas coerentes com esta ponte curta. Conservá-lo aqui evita uma oscilação de cabeça/apoio entre C1 e G0; **não é uma solução de peso para o restante do golpe**. Um golpe completo ainda precisa de atuação e retirada convincentes, não uma fila de braços trocados sobre esse tronco.

Os ombros ficam ancorados na camisa: os 14 pixels da raiz próxima em y31..33 e os seis da raiz distante em y31..32 são iguais em C1 e G0 e permanecerão RGBA exatos. Nenhum braço inteiro, mão ou bloco de textura será transladado, escalado ou girado para alcançar a meta. O movimento local será redesenhado a partir dessas raízes, mudando dobra e volume de cotovelo/antebraço; o contorno deve explicar a articulação, sem um cuff que deslize sobre a camisa.

| Cadeia | Desenho proposto e ligação |
|---|---|
| Próxima | Manga parte da raiz junto a `(29,33)`; dobra continua à esquerda em torno de `(26..27,36..37)`; antebraço retorna para direita/baixo, passa por cuff creme e forma palma/polegar reais ao redor de P `(29,38)`. É menos baixa que G0, sem recuo lateral extra. A faixa planejada da mão é x28..31/y37..40. |
| Distante | Raiz junto a `(36..37,32)` preservada; manga/cotovelo formam arco à direita em torno de `(40..41,35..36)` e o antebraço retorna à palma S `(37,36)`, com cuff lateral distinto. A mão fica em x36..39/y35..38, separada da mandíbula e da palma próxima. Não copiar a posição de cotovelo de G0 e só trocar o pixel do socket. |

Essas coordenadas de articulação são volumes raster de desenho, não ossos/comprimentos certificados. A cadeia primária mantém a direção planejada `(30,37)→(29,38)→(29,39)`; a secundária mantém `(37.7274,34.9294)→(37,36)→(36,37)`. O adendo geométrico já fechado sustenta essas metas; não foi feita nova busca ou conta de cobertura.

## Máscara mínima solicitada

Partir do core C1 e das camadas G0 como referência de coordenadas/paleta; desenhar uma T1 nova somente em **111 coordenadas explícitas: 59 próximas e 52 distantes**. `mask_proposal.json` contém cada ponto e as fileiras inclusivas. É um envelope pequeno proposto, não prova de mínimo absoluto nem autorização de preencher todos os pontos.

A máscara próxima é subconjunto das antigas 103 coordenadas de G0, reduzida a y34..42. Ela inclui a borda inferior antiga que precisará ser restaurada/limpa quando a palma subir. A distante fica em y33..39, dentro da caixa máxima de referência G1 x32..43/y30..44; isso não transfere a antiga autorização de G1 para uma nova arte. Todos os RGBA fora da união devem continuar literais na camada de braços G0, inclusive os 20 pixels das raízes e os seis de restauração de tecido distal em y40..42.

O **PNG core inteiro**, cabeça/mandíbula, coluna/roupa fora das camadas, pernas, solas, canvas 64, pivot `(32,60)`, registro `(0,0)` e densidade 47/56 permanecem literais. A máscara não alcança o rosto ou os pés. O desenho não exige deslocar o ombro corporal; se a articulação não ler com esse limite, a candidata deverá ser retida com a falha mostrada antes de pedir expansão.

## Duas palmas reais e camadas

P `(29,38)` ainda é contorno escuro nas fontes C1 e G0: terá de virar uma palma real conectada, com polegar/dedos/contorno, cuff e antebraço próprios. S `(37,36)` já coincide com pele em G0, mas essa coincidência **não autoriza relabelar o socket aceito de G0**, que continua `(36,37)`. A T1 terá outra cadeia e sua própria medição da pele nos dois pontos.

Entregar braços completos e um subconjunto frontal RGBA exato de cuff/antebraço/palmas que envolva o cabo; nada de dois pontos de pele soltos. As duas cadeias devem permanecer identificáveis, conectadas às mangas por 4-adj e sem terceiro membro/ilha. A contagem de pixels de pele será registrada, mas não substituirá a leitura anatômica.

Ferramenta curta curada E literal, SHA `744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215`, separada do corpo. Manter anchors P `(14,32)`, S `(14,24)`, aresta `(24,9)`, canvas 40×56, partição completa e transform rígido. Hierarquia: cauda−10, core−1, braços0, trecho útil10, punhos/cuffs20. Não mover a ferramenta para caber nos novos punhos nem ocultar erro apagando pixels. Nenhuma fixture T1/origem nativa foi inventada nesta proposta; uma futura prova estática usará o bind canônico autorizado e o perfil proposal02 literal.

## Critérios antes de avançar

1. Uma candidata estática própria após autorização: mãos opacas mensuráveis nas duas metas, mangas/cotovelos/cuffs completos, máscara exata e core/apoio literais. Fonte/receita/máscara/delta/recibos separados, sem tocar pacotes aceitos.
2. Comparação C1/T1/G0 em 1× e 4× e camadas isoladas: cotovelos continuam reconhecíveis, raízes ficam fixas e o punho não recua. Conferir a 47 px que o cuff não desaparece nem vira um toco. Se a máscara ou a atuação falhar, reter antes de ampliar.
3. Só depois de parecer estático, considerar hold Main separado com a ferramenta curta. Elegibilidade de palmas e hold não aprovam troca de fonte, continuidade ou ciclo.

O envelope de 18 fontes é planejamento revisável, não lote autorizado. Nenhuma outra T, preparo ou intervalo foi iniciado. Curva, seleção de tempos e retirada de 126 ms permanecem intocados; este plano não aprova o retorno. Zero Workbench, geração, PNG novo, Godot, import ou GPU. O hold G0 fechado e seus índices permanecem preservados.
