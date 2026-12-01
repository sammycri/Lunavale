# Picareta norte — fonte isolada 01

Estado atual21/10: a fonte isolada continua aceita apenas como insumo. A [pose corporal N0,45 anterior](contact_phase045/README.md) permanece bloqueada para gesto pela leitura do cabeçote. A [candidata N03](rig_candidate03/README.md) entrega um giro curto proposto, prefixo/retorno numericamente viáveis e UMA revisão gratuita dos braços0,45; core/boots intactos. O cabeçote emerge lateralmente no Main1× (14pixels metálicos contra5anteriores), ainda com leitura estreita. Aguarda revisão independente da pose e nova matriz de contato; não há gesto/ciclo ou publicação aprovados.

Entregue para revisão de arte/rig, sem publicação. A fonte é uma vista norte própria, desenhada do zero no PixelLab Workbench: cabo diagonal encurtado pela projeção e cabeça de metal mais rasa. Não foi girado, espelhado ou remontado o bitmap leste. Os sete tons são exatamente os da família leste.

![Fonte norte ampliada por nearest-neighbor](static_01/evidence/isolated_north_8x.png)

O original transparente tem 40 × 40 pixels; a densidade proposta continua 47/56, com `scale_height = 56`. O envelope opaco é `[5, 5, 37, 34]` (limite superior exclusivo). A comparação E/N alinha os canvases originais, não mãos ou corpo: a ferramenta E permanece 40 × 56, e a N é 40 × 40. Não houve reescala da fonte para produzir os arquivos originais.

| Ponto nativo | Coordenadas | Material conferido |
| --- | --- | --- |
| Aresta física de trabalho | (13, 11) | Metal claro opaco |
| Empunhadura primária | (14, 22) | Madeira clara opaca |
| Empunhadura secundária | (17, 18) | Madeira clara opaca |
| Olhal nominal de desenho | (23, 10) | Metal opaco |

O [contrato estático](static_01/tool_contract.json) guarda o ponto físico e o pequeno triângulo dentro do pixel de metal, com 496 amostras opacas. Isso verifica a fonte; não certifica um colisor ou contato em jogo. Os grips estão separados por 5 pixels nativos, contra 8 na revisão 02 da vista E. A razão 0,625 é uma hipótese de projeção autoral dos mesmos pontos proporcionais do cabo; o olhal nominal não é uma medição 3D calibrada. Material futuro da mesma vista deve preservar corpo rígido, pontos e comprimentos; outras direções exigem desenho próprio.

## Hipótese para o próximo gate

A [análise de extremos 2D](static_01/kinematic_hypothesis.json) mantém os pés, pivô `(32,60)` e registro N `(0,2)`. Propõe desenhar uma inclinação de tronco de 5 pixels lógicos para a direita, sem deslocar ator ou bitmap. Usa separadamente os comprimentos de braço/antebraço esquerdo e direito da referência E. Nos dois extremos ilustrativos, existem soluções geométricas de duas articulações, com folga mínima de 1,119 pixel nativo. Nenhum ramo de cotovelo foi escolhido ou pintado.

| Hipótese de ponta, relativa aos pés | Esquerdo: distância / cadeia | Direito: distância / cadeia |
| --- | --- | --- |
| Próxima `(0,-20)`, r8 apenas como tensão de projeto | 14,493 / 15,867 | 14,233 / 15,353 |
| Máxima `(0,-37)`, r25 | 6,803 / 15,867 | 14,173 / 15,353 |

Essa conta não aprova anatomia, posição real de ombros, palmas, trajetória contínua ou um alcance mínimo de produção r8. A folga no braço direito é pequena. Uma guia corporal autorada ainda pode revelar que o gesto não funciona; nesse caso é necessário revisar o desenho/rig, sem alongar braços ou escolher pose em função do alvo.

A ponta próxima cruza o tronco e a máxima cruza a região do cabelo. O metal lateral pode ajudar a leitura, mas a fonte isolada não prova a visibilidade. O próximo gate precisa mostrar preparação emergindo acima/lateral da cabeça e entrada, contato e saída com oclusão normal. Uma ocultação momentânea correta é aceitável; o gesto inteiro escondido não é. Não se autoriza colocar a ferramenta inteira à frente do corpo, recortar transparência no personagem, mudar os pés, remover o registro N ou ampliar contato invisível.

## Evidência e custo

Fonte original: `static_01/pickaxe_starter_north.png`, SHA256 `2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4`.

Pedido, receita, recibo e cinco exports originais estão preservados em `static_01/`. Drawing ID `da086e95-0306-4ef0-a857-91229e3ac421`. Workbench exato gratuito: **0 gerações incluídas, US$ 0**; recibos de saldo antes/depois 848 → 848. Nenhuma correção local foi consumida; no máximo uma permanece autorizada. Não há débito no kit, ação E, enxada, dash ou parada.

O [parecer da fonte](static_01/visual_review.json), [auditoria dos pixels](static_01/geometry_audit.json), [verificação focada](static_01/verification.json) e [índice de bytes](index.json) delimitam a entrega. `reference_snapshot` conserva as referências lidas no fechamento, com hashes; isso não afirma que houve captura de corpo antes ou depois da autoria.

Na entrega isolada01 não houve GPU, corpo, ciclo, World/input, LOS, mineração ou publicação de catálogo. As etapas posteriores e seus limites constam nos handoffs específicos abaixo; a fonte original da ferramenta permanece intacta.

## Guia rígida N02 entregue

A coordenação aceitou esta fonte apenas como insumo estático. A [guia N02](rig_guide02/README.md) usa o contrato compartilhado de0,42s e a retirada do prefixo, sem gerar corpo/ciclo ou publicar no normal. O filme e os cortes1× estão em `evidence/rig_guide02/`; 18fontes ficaram estáveis, 90quadros/30fps. A oclusão parcial e margens estreitas de braço continuam explícitas: não há aceite de gesto ou anatomia.
