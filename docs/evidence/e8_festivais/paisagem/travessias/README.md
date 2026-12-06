# O que acontece quando o caminho cruza a borda

No primeiro desenho de uma área, o jogo buscava as telas de fundo, os moradores, as folhas das árvores, as fachadas, as luzes e as faixas do festival. O custo aparecia na mesma atualização em que o jogador cruzava a borda. Aproximar-se da passagem agora dá tempo de buscar parte desse material. A troca de área continua imediata no ponto onde o caminho termina.

| No Windows com RTX 3060 Ti | Entrada anterior | Entrada preparada |
|---|---:|---:|
| Mediana do quadro da travessia | 60,19 ms | 22,44 ms |
| Percentil 95 do quadro da travessia | 76,00 ms | 32,13 ms |
| Mediana dos demais quadros da corrida | 5,68 ms | 5,89 ms |
| Percentil 95 dos demais quadros | 8,12 ms | 8,67 ms |
| Mediana da travessia no modo de leitura sequencial | 62,06 ms | 23,54 ms |

A prova alterna a antecipação ligada e desligada para oito percursos de corrida. Foram 64 travessias em cada modo de leitura, com hash idêntico de posição por quadro em cada rota. O tempo inclui o desenho na câmera 960 × 540 e a gravação normal da mudança de área. O começo da corrida é preparado por uma posição no caminho, o restante usa teclas direcionais e Shift. A medição foi feita durante o percurso de calendário em outra área de trabalho. A pausa diminuiu, e algumas entradas ainda passam do intervalo de 16,67 ms de uma tela de 60 Hz. As medidas do modo sequencial são da mesma máquina. O [teste de dispositivos](../portatil/README.md) descreve o navegador e o Android emulado.

## Leitura ao se aproximar

O caminho aponta para uma área vizinha a partir de 256 pixels de distância. Guarda apenas a escolha mais próxima e solta as referências ao se afastar, mudar de destino, sair ou terminar a chegada. Uma fila de duas leituras chama [o carregamento em segundo plano da Godot](https://docs.godotengine.org/en/stable/tutorials/io/background_loading.html) quando a plataforma oferece [suporte a múltiplas linhas de execução](https://docs.godotengine.org/en/stable/tutorials/export/feature_tags.html). No navegador, a leitura sequencial prepara uma imagem por atualização. Uma entrada sem preparação continua pelo carregador comum.

O limite para as imagens antecipadas da paisagem é 10 MiB. As passadas de moradores que já estão na área vizinha têm um limite próprio de 24 MiB nominais de textura. O arquivo de passos mantém também a imagem na memória principal para ajuste dos pés. A fase de cada passo e a rota continuam sob controle da simulação. Quando há festival, as duas camadas de som são buscadas na aproximação. O máximo observado foi 8,93 MiB de paisagem e 22,50 MiB de passadas, que passam a servir ao próprio desenho após a entrada.

As imagens antigas citadas no manifesto da campanha eram abertas em conjunto no título. Agora a consulta a cada símbolo carrega a imagem correspondente no momento em que o cenário a pede. Na mesma sequência com oito áreas, o monitor de texturas da Godot marcou 344 MiB no título antes da mudança e 218 MiB depois. A entrada da mina passou de 384 a 258 MiB. As expressões dos moradores, ícones de itens e retratos conservaram os mesmos arquivos e coordenadas.

## Mesma coleta e mesmos caminhos

Regiões com terreno já pintado dispensam a união de polígonos e os tufos do antigo piso. Os 580 números sorteados para essa decoração continuam sendo consumidos para manter a geração dos recursos. As verificações de distância durante a distribuição de itens usam segmentos de caminho próximos. O cálculo final é o mesmo da projeção original. Um teste compara a versão anterior e a atual em 896 combinações de dia, região, semente, nível da casa, adoção e descoberta de Clóvis. Foram 788.592 comparações sem falha, com 390.264 pontos de caminho e água, estado final do sorteio, insetos, receitas de coleta e obstáculos.

## Reprodução e registros

Os [resultados](intervalos/dados.json) incluem médias posicionais, percentis, tetos e amostras. Os arquivos compactados da mesma pasta preservam os dados de cada atualização. [curva.gd](curva.gd) aceita `--serial`, `--short`, `--ritmo` e `--study`. A medição padrão usa o jogo principal e quatro pares por rota. [memoria.gd](memoria.gd) consulta as imagens nomeadas no catálogo e o monitor global da Godot. [sementes.gd](sementes.gd) verifica as posições. Os três roteiros exigem perfil separado como no [ensaio de calendário](../../calendario/README.md). [visiveis.gd](visiveis.gd) e [agrupar.py](agrupar.py) reconstituem a lista de sugestões de leitura a partir das imagens das quatro estações.

## Entrada nas casas mobiliadas

O jogo também antecipa a leitura do interior durante a aproximação da porta, com distinção das duas ampliações da fazenda e do quintal de cada estação. A zona de antecipação acompanha a largura da passagem. Ao se afastar da porta, a seleção volta a seguir o trajeto do jogador. A memória de imagens antecipadas permanece limitada.

A [comparação nas casas](intervalos/casas.json) alterna passagens com e sem preparação. Cada modo de leitura percorreu 31 plantas em 124 idas e voltas (248 travessias) e executou 814 verificações. Com a leitura em segundo plano, a mediana do primeiro quadro no interior caiu de 23,18 para 17,74 ms, e o percentil 95, de 38,30 para 24,65 ms. Na saída, a mediana passou de 37,43 para 36,61 ms. A caminhada teve percentil 95 de 11,63 e 11,68 ms respectivamente. A série ainda teve quadros isolados acima de 200 ms. Na leitura sequencial, a entrada passou de 23,44 para 16,87 ms. Esses números foram medidos no Windows. Os dados de cada travessia e uma sessão com marcação das etapas de salvamento estão em [intervalos](intervalos/). O trecho de salvamento participa do custo de voltar à rua. As garantias de gravação e recuperação foram mantidas.

O [roteiro](../casario/soleiras/tempo.gd) aceita `--pair` e `--pair --serial`. O [resumo](casas.py) apresenta mediana, percentis 95 e 99 e máximo em ms nessa ordem. Em uma janela privada, o tempo do primeiro desenho inclui sincronização da GPU e outras tarefas do computador. A comparação vale para a mesma rota e aquele conjunto de execuções.


## Repetição na versão integrada

A jornada de dois anos estava em execução na mesma máquina. Os pares abaixo são da versão que já inclui minas, casas, iluminação e estante. Convém comparar as duas colunas da mesma linha. A carga de outras sessões variou entre a medição histórica e esta repetição.

| Percurso | Sem antecipação, mediana / p95 em ms | Com antecipação, mediana / p95 em ms |
| --- | --- | --- |
| Chegada a outra região, leitura em segundo plano | 118,21 / 150,54 | 48,40 / 58,97 |
| Chegada a outra região, leitura sequencial | 112,70 / 141,78 | 46,61 / 52,86 |
| Entrada em casa, leitura em segundo plano | 26,34 / 37,86 | 20,39 / 26,86 |
| Retorno à rua, leitura em segundo plano | 46,76 / 60,47 | 45,27 / 58,93 |
| Entrada em casa, leitura sequencial | 23,06 / 35,96 | 18,84 / 23,25 |
| Retorno à rua, leitura sequencial | 43,44 / 56,27 | 45,74 / 58,08 |

Os percursos entre regiões passaram nas 128 travessias. Nas casas foram 248 travessias e 814 verificações em cada modo. O benefício se concentra nas chegadas. Há trabalho durante a aproximação. O percentil 95 dos quadros de corrida subiu de 17,18 para 18,22 ms no primeiro caso. Ao retornar à rua, o custo persiste e a diferença na série sequencial foi desfavorável. O [estudo do primeiro movimento](inicio/README.md) isola outra fonte de espera, a preparação das rotas dos moradores, e comprova que a correção mantém os pontos transitáveis.

