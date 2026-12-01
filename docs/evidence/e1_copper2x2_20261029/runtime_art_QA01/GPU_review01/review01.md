# Cobre 2×2 — revisão artística independente GPU01

29/10/2026. **Retido o aceite da apresentação em contato. Não publicar este mineral no catálogo normal nem ampliar o lote visual com base no verde funcional.** O corpus é GPU real e tecnicamente íntegro; a retenção vem das imagens, não de uma captura inválida.

## O que examinei

A execução na raiz original usa `test_copper_large_visual_matrix.gd` d3432836, família normal publicada e cobre take02 exatos, starter/60Hz,12 pares/36 gestos. Console e registro identificam Windows/OpenGL Compatibility/NVIDIA RTX3060Ti; `rendering_device_available:false` é coerente com esse backend e não transforma a execução em headless. O [gate técnico independente1113/0](../../runtime_QA01/matrix_gpu_technical_gate01.json) confere os1092 PNGs960×540 com pixels/hash iguais ao readback, foco estável e99 fontes intactas. Seu aceite não foi usado como aprovação artística.

Abri os originais integrais f00000 e f00013 em1×. Para todos os12 pares li os30 quadros do primeiro ciclo em pranchas de recortes nativos1×, os vizinhos anterior/primeiro efeito/posterior em nearest3× e cinco estágios de cada ciclo de quebra/vazio. São480 quadros de gesto distintos, mais a aproximação f00000; não afirmo ter observado opticamente os1092 quadros inteiros ou assistido a um vídeo em tempo real. As36 pranchas, caixas fixas e índices de origem estão no [manifesto auxiliar](boards_manifest01.json). São cópias CPU dos PNGsGPU, sem redesenho, ajuste de posição ou mistura de tempos; os originais permanecem intactos.

## Contato no instante do efeito

O primeiro efeito é K2,150ms nas vistas não sul e200ms nas vistas sul, primeiro tick60Hz após140/190ms. Os quadros posteriores K3 não corrigem retroativamente esse instante. A leitura abaixo acompanha a sequência, sem deduzir contato de uma coordenada calculada ou da faísca.

| Par | Primeiro efeito real | Leitura visual |
|---|---|---|
| south_left | f00013/K2 | Metal visível acima da borda da rocha, com chão/vão entre eles. HP já caiu2→1. O golpe lê-se no ar. |
| south_right | f00104/K2 | Repete a separação acima da borda; a célula diferente não aproxima o metal da massa. |
| north_left | f00192/K2 | Cabeça da ferramenta e pegas encobertas pela cabeça/corpo do personagem. Faísca na rocha não permite certificar contato escondido. |
| north_right | f00283/K2 | Mesmo limite óptico: ferramenta não legível no instante do efeito. Não certifico uma interseção invisível. |
| east_top | f00374/K2 | Cabeça metálica exposta fora/acima do ombro superior esquerdo da rocha; o efeito ocorre sem contato visível. |
| east_bottom | f00465/K2 | Metal chega ao contorno frontal/lateral esquerdo, mas a resposta amarela aparece acima, no topo, separada do ponto visível de ataque. Não concedo aceite do conjunto metal/face/faísca. |
| west_top | f00556/K2 | Metal exposto fora/acima do canto superior direito. A massa não alcança o golpe no instante do efeito. |
| west_bottom | f00647/K2 | Metal encosta no contorno frontal direito, enquanto a faísca aparece mais acima no topo. Mesma separação de apresentação observada em E baixo. |
| southeast_corner | f00741/K2 | Cabeça exposta no chão/ar antes da borda diagonal da massa; a descida não chega à superfície quando HP muda. |
| southwest_corner | f00832/K2 | Repete o vão acima/fora do canto diagonal. |
| northeast_corner | f00920/K2 | A cabeça metálica está visível abaixo/fora do canto frontal esquerdo, afastada da superfície onde aparece a resposta. Não é um caso inteiramente oculto. |
| northwest_corner | f01011/K2 | Cabeça visível abaixo/fora do canto frontal direito, com separação da resposta no topo. Não herda a impossibilidade de leitura de N. |

Exemplo íntegro: [f00013 original](../../../../../test-results/e1_copper2x2_20261029/matrix_gpu01/native/frame_00013_case00_cycle0_gesture_tick.png); seus [vizinhos3×](south_left_effect_neighbor3x.png) mostram o mesmo vão antes/depois do efeito. Os pares altos/baixos E/W foram examinados separadamente: o contato frontal aparente dos baixos não aprova os altos, e uma faísca no topo não prova que o metal chegou até ela. Em S/SE/SW não leio uma resposta de impacto junto à cabeça que resolva o vazio observado.

## Apoio, oclusão e remoção

A massa larga, única e baixa mantém quatro inclusões de cobre legíveis no chão real. A escala é coerente com uma rocha grande e não vejo neste corpus novo deslocamento da massa entre reservas. O apoio e os planos claros/escuros continuam a leitura de volume da fonte aceita; isso é um aspecto favorável restrito a estas imagens. Não aprova a mina inteira, outros pisos ou a distribuição do catálogo.

O personagem à frente da massa nas vistasN encobre parte da rocha/ferramenta; essa oclusão não é por si um defeito e não autoriza pintar partes ocultas ou alterar sort para fabricar prova. Nas diagonaisNE/NW, parte dos braços pode estar encoberta, porém a cabeça metálica relevante permanece exposta emK2; por isso os vãos ali são observações visíveis. As sequências não mostram corpo/ferramenta trocando de tier ou regressão nova de identidade; também não constituem certificação universal de anatomia ou fluidez.

Nos estágios do segundo gesto a rocha desaparece emHP0, o gesto continua e volta ao repouso; no vazio seguinte ela não reaparece. Isso é coerente com a remoção funcional já demonstrada. O desaparecimento e o texto `+1 Minério de cobre` não são uma animação de fragmentação nem itens caindo no chão: esses critérios permanecem nos seus cartões próprios, sem serem aprovados aqui.

## Próximo gate

Análise causal de alcance/aproximação, célula congelada, raster/volume e apresentação deve preceder a proposta de correção. Não mover ator, minério, face, faísca ou timing para esconder os vãos, nem acrescentar uma exigência de ponta fina para permitir dano: a autoridade continua sendo a célula capturada inteira. NovoGPU só depois de uma proposta revisável; repetir a captura atual não resolve o defeito.

Preservados [protocolo01](../protocol01.md), [adendo02](../addendum02.md), fonte artística take02 e a prova funcional Main02. Este parecer retém somente a apresentação do piloto cobre2×2 nos12 pares; não revoga por inferência a mineração8×4 já publicada, não aprova contato oculto, outros tiers/taxas, publicação do mineral ou encerramentoE1. Nenhum motor, janela, serviço de geração, arte, runtime ou harness foi executado/editado por este revisor.
