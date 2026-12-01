# Contato da picareta nas vistas leste, oeste e diagonais para cima

A bancada reaproveita a pose de contato publicada da picareta inicial e fixa um ponto no contorno metálico de cada vista. A célula selecionada é calculada a partir desse ponto. O jogo continua aceitando o gesto no vazio. O efeito visual observa o metal e o cobre no quadro de contato. A bancada mede dano e custo separadamente.

Os oito ensaios usaram cobre 1×1 e 2×2 gerado no piso original, com aproximação por input a 60 Hz. As duas diagonais para cima passaram no 1×1. Nos outros seis pares de vista e tamanho, o primeiro acerto consumiu a energia e alterou o HP uma vez, mas deixou vãos de 1 a 5,66 px. Esses ensaios pararam no primeiro desvio visual. As poses laterais e o cobre 2×2 exigem medir a aproximação até a colisão antes de escolher novos pontos de contato. O [recibo](review01.json) e o [arquivo](native_pilot01.zip) conservam as oito execuções.

Para reproduzir, use o Main de referência `03559686` e a bancada `tests/test_mining_head_cell_published01.gd` pelo `tools/run_scoped_candidate.py`, com `-- --only-60`. Defina `LUNAVALE_MINING_REVIEW_VIEW` como `right`, `left`, `up_right` ou `up_left` e `LUNAVALE_MINING_REVIEW_FOOTPRINT` como `1x1` ou `2x2`.

A [varredura leste](east_scan_review01.json) mediu seis trajetórias até a colisão, com 127 posições nos dois tamanhos. Nenhum dos 71 pontos do aço separou todos os contatos visíveis dos vãos. Trocar apenas o ponto de seleção atrasaria alguns acertos válidos ou manteria outros com vão. O [arquivo complementar](continued_probes01.zip) também preserva as duas primeiras execuções norte. Elas compilaram e pararam no gesto vazio porque o observador de oclusão ainda não tinha as novas fontes registradas. O resultado norte no cobre permanece em aberto.
