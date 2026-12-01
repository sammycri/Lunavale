# Cinco vistas da rede curta

Foram autoradas nove poses de corpo e nove de ferramenta para leste, oeste, sudoeste, nordeste e noroeste. Cada vista usa a sua própria silhueta e os apoios fixos dos pés. A rede tem o mesmo aro menor dos pilotos sul e sudeste. A malha acompanha a descida e se dobra na recolha.

| Vista | Centro do aro relativo aos pés no contato | Distância da palma ao centro | Maior passo na descida |
| --- | --- | --- | --- |
| Leste | +24,34, −1,68 px | 17,80 px | 9,23 px |
| Oeste | −24,34, −1,68 px | 16,66 px | 9,23 px |
| Sudoeste | −17,62, +15,11 px | 21,79 px | 12,59 px |
| Nordeste | +22,66, −22,66 px | 12,78 px | 10,91 px |
| Noroeste | −22,66, −22,66 px | 12,78 px | 10,91 px |

O topo aparece aos 32 ms no leste, oeste e sudoeste e aos 65 ms nas duas diagonais traseiras. O centro mantém o mesmo eixo horizontal até o contato aos 160 ms. A abertura usa os vértices internos do aro e o raio de 3 px do inseto.

Na primeira composição sudoeste, a bota escondia a mão no contato. A segunda versão desloca palma e cotovelo para o lado da silhueta. A máscara confirma 12 dos 15 pixels projetados da mão visíveis no contato. Nas outras quatro vistas, a mão fica inteira. A [prancha de máscaras](five_contact_masks_3x02.png) mostra a silhueta do corpo, a ferramenta visível e o contorno interno do aro. A [prancha a 30 Hz](five_30fps_2x02.png) e os GIFs [1×](five_antes_depois_1x02.gif) e [2×](five_antes_depois_2x02.gif) cobrem o movimento completo.

O perfil privado é `res://assets/art/net_actions_v1/five_vertical_candidate02.json`, SHA `98ce3e1376d3292dbce197f82b32de6d8ff8059c55824091c0f87716a0cb36b1`. Preserva as três outras vistas da base publicada para que os pilotos norte, sul e sudeste possam ser combinados separadamente. O [recibo da versão](source_receipt02.json) registra os PNGs e as trajetórias. Os quatro desenhos do Workbench foram manuais. [Primeiros cinco pacotes](download_receipt01.json) · [Pacote sudoeste revisto](southwest_download_receipt02.json).

```powershell
python -B docs/evidence/e1_net_five_views_20261112/author_five01.py
python -B docs/evidence/e1_net_five_views_20261112/author_southwest_successor02.py
python -B docs/evidence/e1_net_five_views_20261112/fetch_layers01.py
python -B docs/evidence/e1_net_five_views_20261112/build_five02.py
```

O Main e o seletor publicado continuam iguais. A verificação no bosque e a composição com os três pilotos aguardam validação.

