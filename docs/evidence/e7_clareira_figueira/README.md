# Clareira da figueira

A trilha agora acompanha as curvas do entroncamento em passos visuais menores, com terra mais lisa no centro e bordas irregulares junto à grama. A folhagem e as folhas caídas fecham pequenos grupos perto das raízes e nas margens. O trecho entre o arco norte, a placa da figueira e os dois destinos mantém área de passagem livre. Os novos detalhes são desenhados no chão. Portais, larguras lógicas, base do tronco e árvores manejáveis continuam regidos pelo mapa original. [Composição do trecho](../../../scripts/e3_whispering_woods.gd) · [Integração no terreno](../../../scripts/vertical_slice_terrain.gd)

## Antes e depois

| Condição | Antes | Depois |
| --- | --- | --- |
| Primavera, dia 1 | [Clareira](primavera-antes.png) | [Clareira](primavera-depois.png) |
| Neve, dia 55 | [Clareira](neve-antes.png) | [Clareira](neve-depois.png) |

As capturas usaram a cena de distribuição em Xvfb privado. A câmera e o percurso se repetiram nas duas versões. O circuito passou pelo norte, pelo entroncamento, pelo leste e pelo oeste e retornou à chegada. A bancada conferiu a mesma base sólida da figueira nas duas estações. Foram **37 verificações gráficas** por variante, incluindo seis capturas, e **31 verificações** no circuito final headless. A suíte de floresta também passou com 67 árvores manejáveis e 63 copas vizinhas no Bosque, além das rotas até o Brejo e Verdelume. [Arco norte](arco-norte.png) · [Caminho leste](caminho-leste.png) · [Teste do circuito](../../../tests/test_e7_fig_fork.gd) · [Teste de floresta](../../../tests/test_e7_forest_layout.gd)

## Tempo de passagem

A primeira implementação calculava o contorno na entrada e chegou a 126,57 ms na primavera e 97,80 ms na neve. As quatro texturas sazonais têm 340 × 200 pixels e somam cerca de 90 KB em disco. O jogo mantém uma faixa ampliada da estação atual em memória. O carregamento usa cópia direta no interior opaco e mesclagem apenas nas bordas. A conferência SHA-256 do raster completo confirmou paridade exata com a composição calculada para as quatro estações. As capturas da composição valem também para o resultado armazenado. [Receita da arte](../../../tools/bake_fork_floor.gd) · [Textura de primavera](../../../assets/art/e7_woodland/fork_floor/figueira-primavera.png) · [Igualdade dos rasters](rasters-sha256.csv)

| Medição local em Windows headless | Primavera, antes → final | Neve, antes → final |
| --- | --- | --- |
| Primeira entrada síncrona no Bosque | 62,95 → 72,35 ms | 42,73 → 44,74 ms |
| Mediana de cinco rasterizações após entrar | 7,41 → 8,31 ms | 6,00 → 9,84 ms |
| p95 da atualização em movimento, 1.086 passos por condição | 4,73 → 4,71 ms | 4,73 → 5,38 ms |

O acréscimo medido na entrada ficou abaixo de 10 ms. A atualização em movimento ficou dentro do intervalo de 16,67 ms a 60 Hz. Esse orçamento é de CPU para a atualização do jogo e os números de entrada são da bancada local. A revisão gráfica em Xvfb conferiu composição, passagem e clima com renderização por software. [Linha de base](desempenho-antes.json) · [Cálculo em jogo](desempenho-calculo-em-jogo.json) · [Versão final](desempenho-final.json)

