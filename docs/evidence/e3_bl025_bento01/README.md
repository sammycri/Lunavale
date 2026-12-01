# Bento na praça e na ferraria

```powershell
./tools/play.ps1 -BentoReview
```

Escolha **Nova história** ou **Continuar** no progresso de Bento. A sessão usa `user://playtests/e3_bento_review/state.json`. Pela manhã, Bento revisa as encomendas perto da fachada e entra na ferraria a pé. Durante o expediente, alterna a bigorna e a bancada.

## Quatro repousos diagonais

O ImageGen integrado partiu das quatro vistas cardinais do próprio Bento. As novas poses preservaram a barba, as mangas cor de ferrugem, os ombros largos e o avental de couro. As duas vistas pela frente mostram o peitilho e a ferramenta no cinto. As vistas de costas mostram as alças cruzadas. A composição registra as botas na escala de 48 px. Nesse primeiro ensaio, nordeste ainda se aproximava do perfil e noroeste da vista de costas. [Capturas na praça](diagonais_na_praca.png) · [Registro dos oito desenhos](registro_48px.png) · [Fonte das diagonais](diagonais_fonte.png)

## Martelada na bigorna

O ciclo de 1 s prepara, levanta o martelo, toca o metal e recolhe. Bento fica ao lado da base da bigorna, com as botas no mesmo ponto durante as quatro poses. O impacto do martelo coincide com a borda do tampo e tem uma faísca curta. O braço e o martelo passam sobre o aço, enquanto a base preserva a oclusão das pernas. A conversa interrompe o golpe. Ao fechar a conversa, Bento volta ao trabalho e muda para a bancada no horário seguinte. [Martelada no jogo](martelada_na_ferraria.gif) · [Contato no tampo](contato_na_bigorna.png) · [Bento na bancada](bancada_apos_bigorna.png) · [Fonte da bigorna](bigorna_fonte.png)

O ensaio partiu da tela de título, registrou as quatro diagonais na praça e acompanhou a travessia de Bento até a ferraria. Viu as quatro poses de martelada, conferiu o ponto de impacto, abriu e fechou a conversa e observou a mudança para a bancada. A rota de Célia voltou a passar na prévia E3. Esse primeiro ensaio ainda usava a caminhada cardinal. [Validação gráfica](validacao_grafica.txt) · [Validação sem janela](validacao_sem_janela.txt) · [Reteste de Célia](regressao_celia.txt)

As pranchas foram criadas com o ImageGen integrado usando a folha original de Bento como referência. O empacotamento usa recortes próprios para o tamanho do jogo e amostragem pelo vizinho mais próximo. [Prompts usados](proveniencia.json) · [Atlas](../../../assets/art/e3_bento_review/poses.png) · [Pivôs e tempos](../../../assets/art/e3_bento_review/bento.json) · [Composição reproduzível](../../../tools/compose_bento_preview.py)

## Marcha nas oito direções

A revisão de nordeste e noroeste de Bento mostra o lado de trás da cabeça, um só ouvido e as alças cruzadas do avental. As novas vistas substituem os dois repousos iniciais na sessão `-BentoReview`. Os oito ciclos usam as botas e a roupa do próprio Bento, registradas a 48 px. Cada ciclo tem 28 quadros selecionados pela distância percorrida, alternando o pé de apoio. [Fonte das novas vistas](costas_fonte.png) · [Nordeste e noroeste em jogo](marcha01/diagonais_de_costas.png) · [Prancha das oito vistas](marcha01/prancha.png)

O controlador mantém a posição registrada da sola durante o apoio. No Godot a 60 Hz, cada trecho reto apresentou os 28 quadros da sua direção com 0 px de deslocamento medido da sola apoiada. Nas sete viradas do circuito, o mesmo pé continuou apoiado. A verificação das folhas encontrou sola visível em 23 a 28 poses por direção, conforme a oclusão. O percurso normal usou quatro rumos, entrou pela soleira da ferraria e repetiu a martelada, a conversa e a ida à bancada. [Duas passadas na praça](marcha01/duas_passadas_na_praca.gif) · [Verificação das folhas](marcha01/verificacao_das_folhas.txt) · [Teste gráfico](marcha01/validacao_grafica.txt) · [Teste sem janela](marcha01/validacao_sem_janela.txt) · [Retestes de Célia](marcha01/regressoes.txt)

A primeira versão da marcha trocava diretamente entre caminhada e repouso. A integração abaixo inclui as duas transições e a revisão do cinto.

## Transições e integração na E3

Bento usa a família completa em `./tools/play.ps1 -E3Preview`, no progresso da expansão. `./tools/play.ps1 -BentoReview` abre a mesma arte em um progresso separado.

A partida tem 11 quadros em cada direção e começa na pose de repouso. Bento sustenta o primeiro pé enquanto o outro avança e entra no ciclo regular após 11 px percorridos. Na parada, três poses recolhem um pé antes de acomodar o outro, em 0,125 s. O ensaio também interrompeu a partida em cada direção e retomou a marcha com o apoio anterior. A revisão do cinto deixou a bolsa no quadril direito visível em nordeste. O martelo fica no quadril esquerdo, visível em noroeste. A edição altera só a região do cinto em nordeste. [Partida e parada no Godot](transicoes01/partida_e_parada_na_praca.gif) · [Prancha nas oito direções](transicoes01/prancha.png) · [Comparação do cinto](transicoes01/cinto.png) · [Fonte da edição](cinto_fonte.png) · [Prompts](proveniencia.json)

Os testes gráfico e sem janela acompanharam Bento da praça até a bigorna, a conversa, a mudança para a bancada e a recarga na ferraria. Nos trechos retos, cada vista exibiu os 11 quadros de partida e os 28 de marcha, com 0 px de deslocamento medido do apoio. No circuito, o pé manteve a posição em cinco viradas e foi liberado em duas ao sair do alcance da perna. A verificação das folhas passou pelas 936 poses de parada, incluindo as que partem de um começo de marcha interrompido. As duas primeiras poses de cada parada preservam a bota e o tornozelo do pé apoiado. Os retestes cobriram a sessão separada de Bento, a praça e a rotina de Célia. [Teste gráfico](transicoes01/validacao_grafica.txt) · [Teste sem janela](transicoes01/validacao_sem_janela.txt) · [Verificação das folhas](transicoes01/verificacao_das_folhas.txt) · [Retestes](transicoes01/regressoes.txt)

O retrato do cumprimento mostra Bento oferecendo a mão e virando uma ferradura. A conversa continua interrompendo o trabalho na bigorna. [Captura e reteste na prévia E3](../e3_bl025_rui_sol_baltazar01/README.md#verificação)
