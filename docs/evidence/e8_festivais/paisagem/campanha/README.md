# Do primeiro nabo ao marco do Abismo

A paisagem nova atravessa toda a história. Para saber se ela continua jogável, partimos da tela de título em perfis vazios. Um percurso segue a trilha de Célia até os créditos, outro vive a primeira semana em outro ritmo, e três voltam à mina depois do desfecho. Também acompanhamos uma partida de vinte dias dedicados à vida da fazenda. O diário de [festas ao longo de dois anos](../../calendario/) trata do percurso com as nove datas de cada ano.

[Registros da campanha](validacao/historias.json) · [28 ensaios](validacao/jornadas.json) · [Diário dos vinte dias](validacao/vinte_dias.json) · [Cenas do percurso](validacao/cenas/) · [Visita aos interiores](../interiores/README.md)

![Clóvis na oficina depois do conserto](validacao/cenas/campanha_10_clovis_desperto.webp)

## Como jogamos

Cada percurso principal instancia `scenes/release.tscn` em um diretório temporário. O piloto conhece os objetos do mapa e o estado da tarefa. Os percursos longos usam a opção de pular a introdução. O [teste da primeira noite](../interiores/README.md) inclui os 26 planos do filme. Ele escolhe um caminho pela geometria, anda pelo sistema normal de movimento e usa os controles do jogo para conversar, colher, lutar, curar-se e navegar nos menus. Não recebe moedas, ferramentas, ingredientes ou marcos de história para chegar aos créditos. Pode consultar o mapa e salvar, sair para o título e continuar. Na partida de teclado também há cliques para apontar a vara na água. Na partida de controle, o direcional percorre os botões a partir do foco que o menu ofereceu, e a alavanca aponta a vara. Na de toque, o piloto usa o joystick e os comandos na tela com margem de segurança.

Um observador na cena registra as classes das entradas recebidas. O percurso de controle deve utilizar somente botões e eixos do controle. O de toque deve utilizar contatos e arrastos. A própria interface transforma esses gestos em ações de jogo e o motor também produz eventos de mouse emulados. Essas duas categorias ficam discriminadas. Nas listas longas, o piloto de toque tenta arrastar o conteúdo e pode tocar a barra lateral para avançar. Nesta simulação no Windows, as três mudanças de posição na lista usaram a barra. O gesto em aparelho físico continua por observar. O teste exige que o número de eventos físicos simulados e o número de entradas produzidas pelo piloto sejam iguais. Cada pressão e soltura conta individualmente. Durante a descida o piloto de controle pode comer pelo atalho de ombro. O de toque precisa abrir a mochila, selecionar o ensopado, consumi-lo, confirmar que a quantidade caiu e fechar a mochila.

O jogo avança em passos de 1/60 de segundo, com a simulação acelerada. Os quadros da tabela medem atualizações lógicas. Só a passagem gráfica usa o renderizador OpenGL. Os tempos do roteiro dependem de uma estratégia previamente definida e não estimam a duração de uma primeira partida humana. Reconhecer uma entrada sem ajuda, entender uma legenda ou preferir um arranjo de móveis são avaliações próprias do jogador.

## Marcos que a partida atravessa

| Trecho | O que a prova exige |
| --- | --- |
| A casa e a horta | Ouvir a mensagem no computador, conversar com Célia, aceitar a tarefa e buscar a enxada no baú. Plantar e regar, passar as noites, colher e retornar para receber o prêmio. |
| Rumo à Aurora | Encontrar Rony, obter o equipamento de Bento e reconhecer a escadaria. Entrar, recolher o saque, confirmar a saída e registrar o progresso. |
| O primeiro guardião e Lume | Descer pela sequência de escadas até o quarto piso. Evitar os ataques anunciados, derrotar o guardião e buscar o saque no chão. Conseguir peixe no lago e madeira no vale para acolher Lume. |
| A Câmara Azul e a oficina | Chegar ao piso 8, levar a descoberta a Clóvis, obter o minério que falta e fabricar duas engrenagens na ferraria. Restaurar o morador na oficina. |
| As três memórias | Preparar as oferendas com recursos ganhos no caminho. O segundo percurso muda a ordem de visita aos santuários e já deixou passar a Feira do Retorno. |
| Pacto e mutirão | Conversar com Amélia, aceitar o compromisso e preparar três porções para a mesa coletiva. O objetivo muda quando o caminho ao núcleo se abre. |
| Núcleo e regresso | Voltar pelo guincho, alcançar o piso 12, enfrentar o guardião, cuidar da raiz e voltar a falar com Célia. Conferir o registro das tarefas, os créditos e o acesso ao Abismo. |
| Depois dos créditos | Na mesma partida, atravessar 24 andares do Abismo. Os seis guardiões aparecem nos pisos 4, 8, 12, 16, 20 e 24. A confirmação do marco final, a saída e o salvamento em Pedra Clara encerram a prova. |

### Resultados

| Partida | Dia | Destino | Verificações | Entradas | Quadros lógicos |
| --- | ---: | --- | ---: | ---: | ---: |
| Direta, teclado e mouse | 5 | Primeiro piso do Abismo após os créditos | 188 | 60.444 | 63.924 |
| Outra ordem, teclado e mouse | 9 | Primeiro piso do Abismo após os créditos | 190 | 60.280 | 68.039 |
| Descida completa, teclado e mouse | 5 | Pedra Clara após o piso 24 | 233 | 80.232 | 83.646 |
| Descida completa, controle | 5 | Pedra Clara após o piso 24 | 236 | 41.645 | 83.650 |
| Descida completa, toque | 5 | Pedra Clara após o piso 24 | 236 | 42.812 | 84.483 |
| Passagem fotográfica, teclado e mouse | 5 | Pedra Clara após o piso 24 | 233 | 80.232 | 83.646 |

As seis partidas usam as novas minas. As duas primeiras começaram antes do último ajuste de leitura na oficina de Clóvis. A passagem fotográfica foi refeita com esse ajuste.

As seis partidas passaram pelos 18 capítulos e conservaram os 18 recibos da história até depois dos créditos. A primeira passou por 77 transições entre regiões. A alternativa, por 93. As entradas do controle se dividiram entre 900 eventos de botão e 40.745 de eixo. As de toque incluíram 1.572 contatos e 41.240 arrastos. Na saída do Abismo restavam oito porções de ensopado e 29 pontos de vida nas partidas de teclado e de controle. Pelo toque, restavam sete porções e 50 pontos. O estoque veio da própria partida. A prova fotográfica registrou 50 momentos e o relatório conserva 26 deles.

Os [dados dos percursos](validacao/historias.json) incluem o estado nos pontos de passagem, recibos, regiões visitadas, saldo, vida e porções restantes. A [galeria](validacao/cenas.json) associa cada captura a um desses momentos. A resolução das imagens vem do próprio jogo. O piloto fotográfico também avança o relógio dos avisos da interface a cada passo. Na transição entre regiões ele atualiza o nome do lugar antes de fotografar, mantendo a hora do jogo. Uma síntese dos [28 ensaios](validacao/jornadas.json) registra os comandos, o resultado, as mensagens de avanço e a assinatura de cada registro de execução.

![Uma entrada da mina durante a história](validacao/cenas/08_escadaria_na_parede_norte.webp)

## Vinte dias em outro ritmo

A segunda rotina acorda, escolhe uma atividade e vai dormir de verdade a cada dia. O terceiro dia é o da colheita e da primeira visita à mina. O quinto é reservado ao turno de Nilo. No sétimo, o jogador monta as bancas da Feira do Retorno. No oitavo, acolhe Lume. No nono, corta e replanta uma árvore. No décimo segundo, conserta Clóvis. Essa manhã também pode ser retomada isoladamente para rever em movimento a conversa na oficina. No décimo sétimo, visita os quartos das irmãs. O dia 19 termina com o pacto no arquivo. A sessão chega ao capítulo 14, com vinte registros diferentes e a manhã do dia 21 salva. O [diário](validacao/vinte_dias.json) permite conferir cada atividade, o clima, o saldo e a assinatura do arquivo daquela manhã. A última manhã começou às 07h03, com 562 ouros. Somando os dias completos, a sessão teve 100.501 entradas e 149.440 passos lógicos. O observador viu esquilos no bosque nos dias 3 e 11 e na fazenda no dia 18, onde registrou a saída da toca, a busca de alimento e a fuga. Esse registro depende do trajeto e da câmera.

A partida final atravessou dois processos. O limite da primeira execução era de meia hora e terminou no dia 20, após dezenove noites gravadas. Na limpeza, o Windows ainda mantinha aberto o registro do motor, e o programa de testes encerrou sem escrever o resumo desse caso. O segundo processo verificou as dezenove assinaturas e carregou a manhã 20 a partir do salvamento feito pela cama. O capítulo, as moedas, o inventário e os 23 recibos coincidiam com os da noite anterior. O jogador percorreu o último dia e dormiu, chegando à manhã 21. Os totais do diário contam as atividades completadas e excluem o trecho descartado pela interrupção. Uma rodada [anterior à nova pintura das minas](validacao/vida_anterior.json) percorreu os vinte dias em um processo contínuo. O limite do programa foi aumentado e a retomada assinada passa a estar disponível se houver outra interrupção.

## Quando Clóvis acorda

Na [primeira captura da oficina](validacao/leitura/clovis-antes.webp), a última palavra da fala ficava cortada. A caixa reservava 78 pixels para texto, enquanto as três linhas precisavam de 85. A barra de rolagem tomava um pouco da largura e empurrava a última palavra para a terceira linha.

O painel agora mede a fala com a fonte e a largura da tela. Se a área de leitura não comportar as três primeiras linhas, o painel cresce o necessário, respeitando a altura disponível. No [mesmo momento da história](validacao/cenas/campanha_10_clovis_desperto.webp), a barra desaparece e toda a frase cabe. Na frase curta, o painel permanece com 228 pixels de altura. Falas compridas continuam rolando pelo controle, toque ou teclado. O [teste de leitura](fala.gd) percorre 36 combinações de proporção, fonte, quantidade de respostas e comprimento da fala. A primeira versão apresentou nove problemas nos [dados anteriores](validacao/leitura/antes.json). Depois do ajuste, [todas passaram](validacao/leitura/depois.json), incluindo o [texto ampliado em 640 × 360](validacao/leitura/clovis-ampliado.webp). A [regressão de conversas](validacao/leitura/conversas.txt) repetiu ofertas reais, aceite e recusa, conversas longas e navegação.

## Circulação e serviços

A [inspeção de postos](validacao/postos.json) percorre o calendário de 56 dias, em tempo seco e com chuva, em intervalos de dez minutos. A cena prepara as condições do fim da história para incluir os moradores que só aparecem mais tarde. Em cada região o teste consulta se o ponto de destino de cada rotina é transitável. Uma segunda prova observa o deslocamento dos 24 moradores em casa, trabalho, pausa e lazer. Outros roteiros examinam uma condição específica, como o serviço da ferraria ou a aparência de uma vitrine entregue, e podem preparar o estado necessário para isolar o caso. Os roteiros principais, a vida de vinte dias e os ensaios isolados estão identificados separadamente no relatório.

| Problema que apareceu na revisão | Ajuste e verificação |
| --- | --- |
| Baltazar tentava parar num trecho ocupado pelo novo muro da praça. | O posto de entrega passou a ficar no caminho livre junto ao muro. A ronda anual examina 216 destinos distintos. A rota semanal do carteiro volta a completar a entrega. |
| Lume chegava em casa e esbarrava no banco de botas antes de se deitar. | Afastamos o banco da cama e passamos a testar o ponto exato do descanso no piso. O percurso do companheiro também faz a visita. |
| Alguns testes históricos ainda procuravam o baú e a cama nas coordenadas antigas. | O piloto procura as peças pelo identificador do móvel e comprova abertura ou descanso após caminhar até a nova posição. A prova de partidas antigas é separada. |
| Uma diferença inferior a um pixel deixava o piloto preso junto ao muro. | Quando fica sem avançar, o piloto corrige a aproximação nos dois eixos. As regras de colisão do personagem continuam as mesmas. |
| Uma prova esperava o cumprimento habitual no dia da feira. | A visita exige a fala específica do morador e usa a opção de mudar de assunto para acessar a conversa cotidiana. |
| No encerramento de uma cena isolada, o motor avisava sobre 146 texturas que ainda estavam retidas. | Reduzimos o caso ao carregamento do script do mundo. A consulta de existência das imagens passou a pertencer à instância do mapa. A regressão rejeita avisos ou erros, inclusive no encerramento. |

## Repetir em progresso separado

A partir da raiz do projeto importado, estes comandos criam sessões independentes. O script `validar.py` aceita um caminho de executável Godot no Windows ou Linux. Para testar uma seleção, acrescente `--only campanha,controle_aventura,toque_aventura`. No Windows, o segundo comando usa uma área de trabalho isolada para registrar as imagens.

```powershell
$g = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$e = "docs/evidence/e8_festivais"
$c = "$e/paisagem/campanha"
$out = Join-Path $env:TEMP ("lunavale-historia-" + [guid]::NewGuid())
python -X utf8 "$c/validar.py" $g "$out/lote" --jobs 2
python -X utf8 "$e/base/capturar_windows.py" --timeout 2200 $g "res://$c/fotografar.gd" "$out/vista" --e3-preview --campaign-sequence --deep-postgame --photos
python -X utf8 "$e/base/capturar_windows.py" $g "res://$c/postos.gd" "$out/postos"
python -X utf8 "$c/resumir.py" "$out/lote" "$out/vista" "$out/postos" "$out/validacao"
```

O limite habitual é de 90 minutos por processo. Se a partida de vinte dias atingir o limite, o comando `python -X utf8 "$c/validar.py" $g "$out/lote" --only vinte_dias --resume` verifica o diário, as assinaturas das manhãs e o motivo da parada antes de aceitar o último arquivo completo. Uma retomada fica identificada no resultado.

Para examinar a fala de Clóvis em vários tamanhos, use `fala.gd`. Para rever a conversa dentro da vida cotidiana, copie a manhã do dia 12 produzida pela partida de vinte dias para uma pasta vazia e recomece só aquele dia. A mesma ferramenta aceita outras manhãs do dia 4 ao dia 20.

```powershell
python -X utf8 "$e/base/capturar_windows.py" $g "res://$c/fala.gd" "$out/falas"
New-Item -ItemType Directory "$out/rever"
Copy-Item "$out/lote/vinte_dias/manha-12.save" "$out/rever"
python -X utf8 "$e/base/capturar_windows.py" $g "res://$c/rever.gd" "$out/rever" --rever-dia --day=12
```

O resumo confere as assinaturas, o fim das seis partidas, as seis vitórias de cada descida longa e a sequência das vinte manhãs antes de montar a galeria. Os arquivos de progresso locais de quem joga ficam fora do ensaio.
