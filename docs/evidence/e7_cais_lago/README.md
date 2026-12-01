# Cais do Lago Sereno

A tomada da fisgada no dia 8 mostrou tábuas estreitas e repetidas, com três faixas chapadas na margem atrás do jogador. O novo cais usa treze tábuas de larguras diferentes, veios, nós e pregos, com a viga frontal aparente e apoios na água. Um encaixe baixo de terra e pedras liga o caminho ao início da madeira. A margem próxima recebe silte, pedras baixas, juncos em grupos e reflexos curtos junto à água rasa. [Composição do cais e margem](../../../scripts/e3_lake_sereno.gd) · [Integração do lago](../../../scripts/world_expansion.gd)

O piso caminhável continua com 192 × 52 pixels. A viga e os apoios ficam abaixo da superfície. A linha da margem acompanha a geometria navegável existente. A arte do trecho de água profunda onde cai a boia preserva contraste com fio, respingo e texto de fisgada.

## Antes e depois na mesma câmera

| Situação | Antes | Depois |
| --- | --- | --- |
| No cais, tempo seco | [Antes](seco-cais-antes.png) | [Depois](seco-cais-depois.png) |
| Fisgada, tempo seco | [Antes](seco-fisgada-antes.png) | [Depois](seco-fisgada-depois.png) |
| No cais, chuva do dia 8 | [Antes](chuva-cais-antes.png) | [Depois](chuva-cais-depois.png) |
| Fisgada, chuva do dia 8 | [Antes](chuva-fisgada-antes.png) | [Depois](chuva-fisgada-depois.png) |

A cena de distribuição foi renderizada em 960 × 540 no Xvfb privado. As duas execuções usaram a mesma posição de partida, clima, relógio e sequência de comandos sintéticos. A rota verifica chegada ao cais, caminhada sobre o piso, bloqueio na borda, lançamento além das tábuas, boia submersa durante a fisgada, uma recompensa e o retorno a pé. Foram **15 verificações headless** e **19 no Xvfb** por variante, incluindo as quatro capturas. [Ensaio direcionado](../../../tests/test_e7_lake_pier.gd)

A regressão do Lago Sereno com isca passou em 4.629 quadros e 5.614 eventos. Ela inclui o empréstimo da vara, caminhada pelo cais, recolhimento, recarga e interação no santuário. Também passaram 309 verificações do conjunto de bordas, vegetação, clima e revelações. [Percurso do lago](../../../tests/test_e3_exteriors.gd) · [Apresentação do mundo](../../../tests/test_e7_world_presentation.gd)


## Custo de preparação

A bancada compara as duas revisões com o mesmo Godot 4.7.2 em Windows headless. Em cada versão ela configura o Lago Sereno nove vezes e pede 80 redesenhos da camada estática. O temporizador envolve a configuração do mundo e, em separado, a gravação real dos comandos de desenho do nó de terreno. A medição representa trabalho na CPU. [Bancada](../../../tests/benchmark_e7_lake_pier.gd) · [Temporizador da camada](../../../tests/timed_lakeshore_world.gd)

| Medição | Antes | Depois |
| --- | --- | --- |
| Primeira configuração | 26,976 ms | 36,518 ms |
| Mediana das nove configurações | 20,985 ms | 19,138 ms |
| Mediana das 80 gravações de desenho | 0,273 ms | 0,413 ms |
| p95 das 80 gravações de desenho | 0,475 ms | 0,465 ms |

O primeiro acesso custou 9,542 ms a mais nesta amostra. A gravação típica da camada teve acréscimo de 0,140 ms e o p95 ficou abaixo de 0,5 ms. As imagens e a fisgada foram conferidas em sessões gráficas privadas. [Amostras anteriores](desempenho-antes.json) · [Amostras após a composição](desempenho-depois.json)

Para repetir em cada revisão, aponte `APPDATA`, `LOCALAPPDATA` e `LUNAVALE_E7_PIER_PROFILE` para a mesma pasta isolada, defina `LUNAVALE_E7_PIER_BENCH` com o arquivo JSON de saída e execute `godot --headless --path . --script tests/benchmark_e7_lake_pier.gd` com o mesmo executável.

