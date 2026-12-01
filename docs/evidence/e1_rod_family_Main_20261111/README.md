# Vara, ensaio privado das oito vistas

O [roteador](../../../scripts/review/rod_family_router01.gd) reúne as fontes leste, sul e as [seis novas vistas](../e1_rod_diagonal_source_20261111/README.md). Cada vista tem uma arte de vara. Os níveis globais de equipamento 0 a 3 passam pelo contexto nativo e não trocam o desenho.

O [Main privado](../../../scripts/review/main_rod_directional_family01.gd) seleciona a vista pela direção efetiva do alvo na água. O gesto em terra usa a direção capturada pela ação. O protocolo já usado em leste e sul continua responsável por descartar a apresentação ao trocar de contexto e por conservar a pose exata de entrada. A sessão do jogo continua responsável pelo custo de energia, pelo ritmo da boia, pela decisão de captura, pela entrega do peixe e pela espera de 350 ms após terminar.

A [bancada](../../../tests/test_rod_directional_family01.gd) registra, em fonte isolada do progresso pessoal:

- 96 sessões previstas, com oito direções, quatro níveis globais e três frequências fixas de simulação. Os nove percursos terminais aparecem na matriz distribuídos entre 30, 60 e 144 Hz.
- 32 gestos secos a 60 Hz. Comparam as fontes rígidas do gesto com as da sessão e conferem ausência de custo, resultado e coleta.
- Em modo gráfico com `--only-60`, amostras consecutivas da soltura de 180 a 330 ms, o ponto de retirada e o gesto seco. Essas imagens devem mostrar se a passagem K3→K4 convence junto à linha e à boia.
- Margens nativas do Lago Sereno e do Brejo Manso. O destino é escolhido pelo código normal após caminhar e orientar por input. Os pontos oeste e noroeste têm margem geométrica menor e podem ser testados primeiro com `--only-view=left` e `--only-view=up_left`.

O [registro de fontes](source_freeze01.json) fixa 1.801 caminhos do ensaio e do jogo de referência. A bancada está pronta para execução pela coordenação. As rotas e a fluência em sessão aguardam leitura do resultado. Sem publicação normal.

