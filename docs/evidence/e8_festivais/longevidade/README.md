# Dois anos de festas na campanha integrada

[Resultados e medições](registro/resumo.json) · [Imagens de cada estação](registro/calendario/) · [Conferência do projeto](registro/fontes.json) · [Notas sobre o percurso e as escolhas](../calendario/README.md)

![Estante da casa da fazenda ao final da partida](registro/calendario/112-root_celebration-obras.webp)

A partida da versão integrada começou na tela de título, no primeiro dia da primavera, e terminou na estante da fazenda no dia 112. O ano de Lunavale dura 56 dias. Foram 111 noites, as nove datas visitadas em cada ano, 12 áreas, 271 mudanças de cenário, 81.341 entradas do piloto e 1.813 verificações. A equipe acompanhou a execução em uma área de trabalho separada, no Windows com Godot 4.7.2, OpenGL e RTX 3060 Ti. Nenhuma falha ou aviso da engine. O [registro da história](registro/publica30/dois_anos.json.gz) contém as datas, os moradores, as obras, os recibos, as despesas e os retornos à cama. Os históricos estão compactados em gzip.

## O que persistiu nos dois anos

O Correio de Volta abriu nas datas 4 e 60. O Varal reapareceu na 69. Barquinhos, Cantoria e Caldos tiveram a segunda edição nos dias 75, 89 e 102. As quatro festas anteriores também receberam duas visitas. A primeira ida e a volta à mesma festa preservaram os convidados esperados e o objeto do ano anterior. A prova verifica as duas obras em cada uma das cinco categorias e os oito recibos das tradições. O saldo começou em 140 ouros, com 390 ganhos e 480 gastos, e terminou em 50. O calendário, as consequências das visitas e o balanço têm a mesma assinatura nas quatro séries. A quantidade de passos varia entre as versões porque a disposição da casa e o percurso mudaram.

| Cenário | Tempo real da execução | Quadros observados | Entradas | Verificações |
| --- | --- | --- | --- | --- |
| Versão com exteriores, acelerada | 14 min 44 s | 16.168 | 82.547 | 1.813 |
| Versão com exteriores, um passo por quadro | 2 h 45 min 24 s | 279.376 | 82.547 | 1.813 |
| Versão integrada, acelerada | 23 min 56 s | 16.250 | 81.341 | 1.813 |
| Versão integrada, um passo por quadro | 2 h 38 min 31 s | 280.310 | 81.341 | 1.813 |

A versão integrada simulou 8.802 segundos de ações com passo fixo de 1/30 s. O tempo real também inclui leitura das cenas, planejamento da caminhada pelo piloto, capturas, gravação, menus e sincronização. A execução acelerada permite vários passos por desenho. A outra pede a atualização da tela após cada passo e limita a cadência a 30 Hz. Esta escolha é específica da cópia de teste. Ambas caminham, compram, participam e dormem usando entradas do jogo. O piloto conhece o destino. A versão testada foi congelada durante a partida. A [conferência](registro/fontes.json) encontrou o mesmo conteúdo em 17.949 arquivos de configuração, aplicação e recursos da cópia e da pasta normal do projeto. A campanha do jogador ficou em diretório separado.

## O que os números dizem sobre fluidez

O monitor de texturas registrou mediana de 427,86 MiB e pico amostrado de 622,76 MiB na primeira versão a 30 Hz. Na versão integrada, foram 255,94 MiB e 444,02 MiB. A série final tem 34 nós de geometria dos moradores fora da árvore durante a simulação e encerra sem aviso de objetos retidos. Os [dados brutos](registro/publica30/quadros.json.gz) incluem amostras periódicas e nas trocas de área. Os números de memória são estimativas da Godot, com intervalos entre amostras.

No jogo integrado, o tempo de processar a lógica do mundo ficou em 2,0 ms na mediana e 4,9 ms no percentil 95, com 30 ocorrências acima de 200 ms em 257.373 atualizações dessa categoria e máximo de 1.224,3 ms. Nas 215 mudanças de área dentro dessa atualização, a mediana foi 30,1 ms e o percentil 95, 60,3 ms. O intervalo observado entre quadros, incluindo o trabalho do piloto e as capturas, teve percentil 95 de 46,5 ms. A preparação da malha do piloto ficou em categoria própria, com 337 ocorrências. A máquina executou outras provas em parte do percurso. O teste permite identificar pausas e confirmar continuidade com sessões longas. Para medir o efeito de cada otimização em condições pareadas, consulte o [estudo das travessias](../paisagem/travessias/README.md). As medições não garantem cadência fixa em outros dispositivos.

## Como repetir

1. Use o projeto importado e a Godot 4.7.2. Em uma pasta nova, fora da aplicação, execute [preparar.py](preparar.py) com o destino da cópia como argumento. Ele registra uma assinatura e ajusta o piloto exclusivamente na cópia.
2. Na cópia, use o [lançador de janela privada](../base/capturar_windows.py) da pasta original com `--timeout 14500`, o executável da Godot, `res://docs/evidence/e8_festivais/longevidade/percurso.gd`, uma pasta de saída vazia e as opções `--photos --cadence`. Omita `--cadence` para a série acelerada. O [roteiro](percurso.gd) exige progresso isolado.
3. [apurar.py](apurar.py) recebe um destino e pares `nome:pasta`. Com os nomes `anterior`, `anterior30`, `publica` e `publica30`, compara os resultados e arquiva a seleção de imagens da última série. Use [conferir.py](conferir.py) no projeto original com o caminho da cópia e o nome de um relatório de saída para conferir o conteúdo da aplicação.
