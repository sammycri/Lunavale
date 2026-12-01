# Cobre 2×2, alcance nordeste pela célula esquerda

Na reserva `ore:1:1:false:1` da mina V2, com semente efetiva 82424, a mira pelo
nordeste já selecionava a célula ocupada `(29,12)` e cobrava o golpe. O bico
da picareta ficava aquém da superfície de cobre. O ajuste candidato avança o
punho 3 px a leste e 4 px para cima, com giro adicional de 4°. O atlas reposiciona
os antebraços e as mãos no impacto e no recolhimento. Os novos recortes
preservam a cabeça, as costas e os pés. Os comandos do cabo e do aço mantêm a fonte,
a escala e as regiões originais.

O golpe de teclado produziu contato de borda em `(941,5; 401)`, dentro da célula
`(29,12)`, com cada uma das quatro picaretas. A inicial passou de 2 para 1 HP.
Cobre, ferro e lunar esgotaram os 2 HP disponíveis. Cada golpe registrou um
evento de impacto, uma marca e um débito de 4 pontos de energia. A checagem
dos dois encaixes da mão passou em 1.324 amostras durante impacto e recolhimento
nos quatro níveis.

O replay focal comparou 29 golpes ao registro anterior. As únicas marcas novas
foram os quatro golpes do nordeste esquerdo. Os contatos anteriores mantiveram as
mesmas posições, incluindo o nordeste direito em `(967,5; 405)` e os 15 contatos
iniciais da reserva. O espelho privado desta rodada ficou em 29/29 transações e
26/29 marcas. Esse espelho parte do ajuste nordeste anterior. A soma com a revisão
sul e as demais direções é exercitada pela matriz integrada em separado. O replay
não fez captura gráfica de janela.

## Reprodução

Use uma cópia privada do espelho do ensaio adjacente
[`rectangular_copper01`](../rectangular_copper01/README.md), com
[`ne_back_turn01.patch`](../rectangular_copper01/ne_back_turn01.patch)
já instalado. Aplique [`ne_back_left01.patch`](ne_back_left01.patch).
Instale [`grips.png`](grips.png) em
`res://assets/art/action_v6/mining_frame_family_candidate01/northeast_back_left01/grips.png`
na cópia. O [gerador](build_ne_left_grips01.py) reproduz o PNG a partir das duas
texturas assinadas listadas em [`grip_atlas01.json`](grip_atlas01.json).

Copie [`focal_rectangles_ne_left01.gd.txt`](focal_rectangles_ne_left01.gd.txt) como `focal_rectangles_ne_left01.gd` para a raiz
do espelho e execute
`godot --headless --path <espelho-privado> --script res://focal_rectangles_ne_left01.gd`.
O teste injeta os pixels do PNG no cache de texturas quando o arquivo recém-copiado
ainda não tem importação no espelho. O código candidato verifica o hash do arquivo
e dos pixels nos dois caminhos. O [resultado nativo](native_rectangles_ne_left01.json)
registra o caminho usado e a restauração do slot de teste.
