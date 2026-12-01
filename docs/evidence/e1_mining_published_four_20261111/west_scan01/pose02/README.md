# Picareta oeste em K2

A pose fixa gira a mesma picareta 33° adicionais para baixo e desloca a empunhadura 1 px para oeste e 4 px para baixo. O ponto de seleção é o centro de um pixel de aço do próprio atlas, em `(100.5, 9.5)`. Cabeça, tronco do plano-base e pés preservam os pixels anteriores. O Workbench desenhou mangas, punhos e duas palmas ligadas ao corpo. A maior diferença entre palma e pega foi de 1,21 px no raster. As palmas novas preservam a visibilidade do aço.

| Rotas de cobre | Vãos antes | Vãos no piloto | Pré-toques no piloto | Colisões com seleção e contato |
| --- | ---: | ---: | ---: | ---: |
| 1×1 | 15 | 0 | 1 | 3/3 |
| 2×2, fileira superior | 16 | 5 | 0 | 3/3 |
| 2×2, fileira inferior | 5 | 4 | 1 | 3/3 |

O [recibo dos 191 passos](west_contact_readback01.json) conserva as 11 divergências com pés, tile, par de pixels e fase da mira. A pose mantém o vazio livre na bancada prevista e melhora a concordância no replay, mas a fileira superior alta passa de um acesso sem seleção a um acesso que seleciona antes de tocar em quatro passos. A prévia [K1→K2→K3](west_k2_compare_2x01.png) mostra o recuo para a pose publicada de K3, cuja fluidez ainda precisa ser verificada em movimento.

Nenhum outro ponto metálico fixo da mesma pose reduz as 11 divergências mantendo as nove colisões com toque. Os dois pré-toques já encostam na superfície opaca. Os nove vãos têm pixels de face possíveis sem antecipar contato em outro passo oeste da amostra.

A [sonda das duas faces](two_copper_faces_probe01.json) refletiu apenas o acréscimo de alfa da coroa leste 02. A reflexão fechou os cinco vãos superiores do acesso oeste, manteve o pré-toque já medido e preservou os 63 passos do acesso leste. Os quatro vãos restantes da fileira inferior compartilham um ponto viável na face direita, em X987 e Y399–403 no minério gerado, aproximadamente X72 e Y63–68 no canvas. A transição aberta de cor da coroa 02 pode orientar uma face inferior ligada à massa. Se for necessário ajustar também a pose, a faixa baixa da fileira inferior é a prioridade. No pior passo, o aço fica a 3 px do minério na horizontal e 4 px na vertical, pedindo avanço para oeste e pequena elevação.

Para a prova no motor, ative `review_main_head_cell_west_grounded01.gd.txt` e `test_mining_scan_west_grounded01.gd.txt` com os nomes correspondentes em `tests/`. Use as três opções de rota descritas na [bancada Oeste](../README.md) e `--only-60`. O scanner confronta cada pé, colisão, tile, vão e quantidade de aço com a leitura arquivada. Preserva divergências no relatório. A reprodução nativa, os golpes e a composição em movimento ainda precisam de execução.
