# Por que a caminhada de um morador interrompia o jogo

Este estudo de BL-105.04 acompanha o [levantamento das paisagens](../base/). A [correção de BL-107.01](proposta.diff) foi ensaiada em cópias isoladas e integrada à campanha local. As medições em janela anteriores à integração usaram o mesmo código executável. A integração removeu uma linha em branco do final do novo script e atribuiu seu identificador Godot. O [manifesto](manifesto.json) identifica as fontes medidas antes e depois. Os dados e o modo de reprodução ficam neste diretório.

## O que o jogador sentiria

Uma caminhada do Otávio entre a estação e a pensão de Pedra Clara podia interromper a imagem até para quem estava na fazenda. O tempo era gasto ao procurar os atalhos possíveis entre os pontos do percurso. Em uma das investigações, 113 verificações de passagem consumiram 326 dos 328 ms da rota. A busca avaliava repetidamente o mesmo terreno, em intervalos curtos, contra todas as colisões. O trajeto registrado começa em (501, 416), contorna o obstáculo em (432, 784) e termina em (570, 938).

O lago tinha outro custo. A cada quadro, a busca da pessoa com quem conversar testava a passagem até moradores do outro lado do mapa, antes de verificar a distância. Na chegada de um morador à área visível, identificamos ainda uma terceira pausa ligada à leitura das animações. Esse custo persiste na proposta de rotas e está isolado em um [estudo das passadas](passadas/).

## Mudança integrada

- A escolha de interlocutor verifica a distância antes de consultar a linha de passagem. A ordem de preferência e o desempate permanecem iguais.
- O roteador de moradores monta um mapa temporário de células de 2 × 2 pixels para cada pedido longo. A área cobre origem, destino e uma folga para desvios. O limite é de 600 mil células de um byte. Água, portas, limites do chão, bordas de colisão e pontos fora da área calculada recorrem à consulta completa. O mapa é descartado ao devolver a rota. Uma árvore removida ou uma porta aberta afetam o próximo pedido.
- No teste de um atalho, uma amostra que certamente atinge um obstáculo elimina o candidato logo no início. Todo atalho aceito passa pelos pontos intermediários e pela simulação de movimento nos dois sentidos. O cálculo do deslocamento usa os mesmos passos e a mesma ordem de eixos do jogador. A mudança dispensa a segunda validação de um trecho já aprovado.
- Só os mundos de navegação dos moradores ativam o mapa temporário. A mina e trechos menores que 48 pixels continuam com as consultas convencionais. Qualquer chão novo com regras próprias precisa implementar seus limites no estudo diferencial ou deixar a otimização desativada nessa área.

## Equivalência observada

| Verificação | Cobertura | Resultado |
| --- | --- | --- |
| [Rotina em execução](capturar_rotas.gd) | 10.080 passos da campanha, 7 regiões em dois horários, 530 pedidos de rota | Trajetórias completas e assinaturas por passo agregadas por cena idênticas. O registro inclui área, posição, rota, rotina, movimento, direção e atividade de cada morador. |
| [Repetição de pedidos](repetir.gd) | 5 repetições dos 530 pedidos por versão | Cada ponto de cada caminho coincide. |
| [Comparação de colisões](equivalencia.gd) | 446.900 posições, 13.125 deslocamentos e 1.680 pares de rotas em 35 lugares, dias 1, 7 e 60 | Zero diferenças. Inclui variação de obstáculos, recursos removidos, acessos e portões. |
| [Escolha da interação](alcance.gd) | 5.979 posições em 19 situações | Seleção idêntica em todas as situações observadas. |

Os [resultados completos](resultados/resumo.json) e os registros [anteriores](resultados/anterior/) e [da proposta](resultados/proposta/) incluem os caminhos, assinaturas, tempos e a configuração da máquina. O ensaio de geometria usa a semente 938762. Os dias distantes são estados preparados. A cobertura de 10.080 passos vem de uma simulação com horários controlados.

## Chegada à praça e volta para casa

No [ensaio preparado para o Correio](grupo.gd), seis moradores partem ao mesmo tempo de suas atividades de chuva no quarto dia. Amélia e Téo saem do arquivo, Célia de casa, Nilo da loja, Dora da cozinha e Baltazar do correio. Cada destino fica em torno do espaço previsto para a triagem. Depois que todos chegam, recebem juntos a ordem de voltar aos seus lugares originais. O ensaio utiliza o simulador da campanha, incluindo cada passagem de porta e estrada, antes de montar a decoração da festa. O objetivo é estressar o cálculo de rotas com vários pedidos simultâneos. Os lugares exatos dos participantes na festa continuam a cargo da montagem da cena.

Na [execução anterior](resultados/anterior/grupo.json) e na [campanha integrada](resultados/proposta/grupo.json) coincidiram os 47 pedidos de caminho, os 4.034 quadros simulados e todos os instantes de chegada. A última chegada ocorreu após cerca de 34 segundos em cada sentido. O pico da simulação de moradores caiu de **174,0 para 4,7 ms** na ida e de **543,2 para 11,3 ms** no retorno. É um único par medido, sem tempo de desenho. A validação do ambiente ocupado pela festa deve considerar também as novas bases físicas e a arte dos participantes.

A campanha integrada passou pelas [quatro regressões existentes](resultados/regressoes.json). Entre elas, há 622 rotas, 864 mil passos de moradores simulados, 41.904 verificações do controlador, correspondência de 28.564 pontos da malha com o cálculo original e cobertura da campanha de compatibilidade.

## Tempos das rotas

Calculamos a mediana das cinco repetições de cada pedido, então os percentis entre os 530 pedidos. A mediana caiu de 3,700 para 0,404 ms, o p95 de **42,531 para 1,625 ms** e o p99 de 145,745 para 3,622 ms. O maior tempo individual, entre todas as repetições, caiu de 169,340 para 4,700 ms. A rota mais custosa de Otávio caiu de 149,347 para 2,809 ms pela mediana. No teste isolado de interação, o pior p95 entre as 19 situações caiu de 6,899 para 0,337 ms.

## Tempos dos quadros completos

A campanha rodou no Godot 4.7.2, Windows, i5-13400F e RTX 3060 Ti, janela de 960 × 540, HUD ativo, sem limite de quadros ou sincronização vertical. Usamos o [mesmo instrumento do levantamento](../base/paisagem.gd), no primeiro dia com céu limpo. Em cada vista, o relógio foi mantido às 10h ou às 21h, com 120 passos de aquecimento seguidos de 600 passos medidos, incluindo a espera pelo desenho. Repetimos três pares, invertendo a ordem no segundo. Foram 50.400 quadros medidos.

A tabela apresenta, em milissegundos, a mediana dos resultados das três execuções para cada estatística. A coluna de pico é a mediana dos máximos observados. Os máximos absolutos estão em `worst_ms` no resumo.

| Cena | p95 anterior | p95 proposta | p99 anterior | p99 proposta | pico anterior | pico proposta |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| farm-dia | 3,69 | 3,69 | 4,06 | 3,99 | 4,39 | 4,46 |
| farm-noite | 4,84 | 4,82 | 13,24 | 5,75 | 164,50 | 8,74 |
| town-dia | 5,65 | 4,71 | 17,34 | 5,63 | 52,85 | 51,41 |
| town-noite | 5,75 | 4,79 | 23,82 | 6,83 | 154,85 | 51,97 |
| lake-dia | 9,89 | 4,95 | 29,63 | 6,08 | 58,79 | 56,05 |
| lake-noite | 9,48 | 5,02 | 27,36 | 6,37 | 153,46 | 56,07 |
| forest-dia | 5,39 | 5,86 | 13,91 | 7,00 | 43,81 | 7,79 |
| forest-noite | 5,55 | 6,00 | 15,04 | 7,19 | 152,79 | 10,58 |
| stone-dia | 7,08 | 4,57 | 16,94 | 5,14 | 60,61 | 57,25 |
| stone-noite | 7,19 | 4,71 | 24,72 | 5,43 | 153,02 | 52,31 |
| grove-dia | 5,92 | 4,92 | 14,63 | 5,31 | 38,55 | 9,18 |
| grove-noite | 5,69 | 4,91 | 23,25 | 5,92 | 151,13 | 52,86 |
| marsh-dia | 9,08 | 5,33 | 28,89 | 6,15 | 49,35 | 48,48 |
| marsh-noite | 9,19 | 5,60 | 15,48 | 6,38 | 153,96 | 9,78 |

Na fazenda à noite, a mediana dos picos caiu de **164,50 para 8,74 ms**. Em toda a amostra o p99 da proposta fica abaixo de 7,2 ms pela mediana de três rodadas. O p95 da floresta subiu cerca de 0,5 ms, apesar de cair a frequência dos quadros mais lentos. No lago e em Pedra Clara, picos acima de 50 ms ainda acompanham a entrada de personagens e o carregamento de suas passadas. A pesquisa sustenta a correção das rotas. Os resultados dependem da máquina, da posição do jogador e dos horários. A concentração de moradores nos festivais e os dispositivos móveis ainda precisam de medições próprias.

## Reproduzir

Com o projeto já importado, use Python 3.10 ou posterior, Git e o executável Godot 4.7.2. Indique uma pasta nova para os resultados. Para medir a janela real, o parâmetro `--gpu 3` usa a área de trabalho privada no Windows e requer pywin32. Sem esse parâmetro, as comparações de rotas, movimento e seleção rodam sem janela.

```powershell
$d = 'docs/evidence/e8_festivais/desempenho'
$exe = 'C:\caminho\Godot_console.exe'
$out = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
python -X utf8 "$d/laboratorio.py" "$exe" --gpu 3 --output "$out"
python -X utf8 "$d/resumir.py" "$out"
```

O [laboratório](laboratorio.py) cria duas cópias dos scripts e cenas e perfis privados para cada processo. As pastas de arte e recursos importados são compartilhadas em modo de leitura durante a execução. Não abra o editor nessas cópias. Os testes aplicam ou desfazem o patch nas cópias conforme a versão local. As assinaturas em `fontes.json` permitem identificar quando a revisão usada difere da registrada. Para apenas refazer a conferência dos dados publicados, execute `python -X utf8 "$d/resumir.py" "$d/resultados"`.
