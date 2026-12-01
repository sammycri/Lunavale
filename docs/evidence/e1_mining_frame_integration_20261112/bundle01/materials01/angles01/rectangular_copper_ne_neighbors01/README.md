# Cobre 2×2, cinco apoios vizinhos do nordeste esquerdo

A pose anterior continua sendo a primeira escolha ao atingir a célula ocupada
`(29,12)`. A candidata tenta um segundo recorte de antebraço quando o bico
fica aquém da superfície assinada. O segundo recorte acrescenta um pixel
para leste e um para cima em relação à pose anterior. Conserva o giro de 4°,
o comprimento da picareta e o apoio dos pés. As duas mãos permanecem sobre
os encaixes do cabo no impacto e no recolhimento.

| Deslocamento do apoio | Marca do golpe |
| --- | --- |
| (−2, 0) | (941; 400,5) |
| (−1, 0) | (941,5; 400,5) |
| (−1, +1) | (941,5; 401) |
| (0, +1) | (942,5; 401,5) |
| (0, +2) | (942,5; 402) |

Cada replay a 30, 60 e 144 Hz confirmou 52/52 marcas na célula congelada, com
os 32 contatos anteriores nas mesmas coordenadas. Os cinco apoios recuperados
passaram nas quatro picaretas. Cada golpe debitou 4 pontos de energia uma vez
e aplicou o dano esperado. Os dois encaixes passaram em 20.460 amostras das
poses ajustadas nos três replays. O jogo normal permanece na versão publicada.

## Reprodução

Sobre uma cópia privada do [ensaio anterior](../rectangular_copper_ne_left01/README.md),
aplique [`ne_back_neighbors01.patch`](ne_back_neighbors01.patch). Coloque o novo
[`grips.png`](grips.png) em
`res://assets/art/action_v6/mining_frame_family_candidate01/northeast_back_neighbors01/grips.png`.
O [gerador do atlas](build_ne_neighbor_grips01.py) reutiliza o autor anterior.
Os pinos da imagem e dos recortes estão no [manifesto de autoria](grip_atlas01.json).

Copie [`approaches01.json`](approaches01.json) e
[`native_ne_neighbors01.gd.txt`](native_ne_neighbors01.gd.txt) como `native_ne_neighbors01.gd` à raiz do espelho. Envie
ao runner os caminhos das aproximações e de um JSON com `rate` e `textures`.
`textures` mapeia o caminho `res://` dos dois atlas ao PNG respectivo. O runner
lê a mina V2 em um slot temporário, usa teclado real e imprime uma linha
`COPPER_MATRIX`. O [recibo](receipt01.json), as [marcas anteriores](baseline_marks01.json)
e os [três resultados nativos](native_ne_neighbors01.json.gz) permitem repetir a
comparação. Esta rodada usou execução sem janela.
