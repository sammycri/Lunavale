# Feira do Milênio · uma tarde que começa antes da aventura

**BL-105.02 · Partida e reprodução verificadas em 5 de dezembro de 2026.** Saímos do quarto de Crono, percorremos as duas praças, a tenda, a clareira do robô, o tablado da dança e a apresentação da máquina. Jogamos as sete atrações com resultado pelo menos três vezes cada. Também fizemos três sequências de dança livre e três travessias na máquina. Em uma das rotas, ganhamos os três presentes da tenda e fomos vê-los em casa. Na rota de história, seguimos Marle pelo portal até a clareira.

O detalhe que melhor explica a feira apareceu no caminho de volta. O prêmio de imitar Crono era outro Crono. No quarto, apertamos o botão de conversa diante do boneco. Ele levantou os braços. Apertamos de novo. Mudou de pose. A brincadeira inteira coube nesse pequeno gesto doméstico. É uma boa pergunta para cada festa de Lunavale. **O que o jogador ainda poderá fazer amanhã com o que fez hoje?**

O [estudo de composição](../base/composicao.md) compara os enquadramentos das partidas. O [caderno do escritor](../narrativa/README.md) reúne depoimentos reais, inclusive a lembrança do almoço e a dificuldade de reconhecer os botões da tenda em um controle moderno. Este diário separa as observações de execução das propostas de produção. Os nomes curtos em monoespaçado identificam quadros recuperáveis pelo [percurso](percurso.json).

## O que foi jogado e como conferir

Usamos a cópia de SNES em português disponibilizada pelo proprietário, identificada pelo conteúdo em `percurso.json`. Os nomes, preços e textos observados pertencem a essa tradução. Usamos o [núcleo Snes9x do libretro](https://docs.libretro.com/library/snes9x/) 1.63, revisão `204ea1c`, em um processo isolado. O controle emulado recebeu direções e botões. Lemos a imagem de 256 × 224 produzida pelo jogo e mantivemos estados temporários para repetir decisões. Nenhuma edição de itens, fichas ou história. Nenhum uso da janela, teclado, mouse ou progresso pessoal do proprietário.

O registro combina percursos consecutivos com retornos a pontos anteriores. Há tentativas de exploração, falhas deliberadas, repetições e uma rota que pagou as três entradas com fichas ganhas normalmente. Nos desafios difíceis, usamos sequências de botões por quadro. Na imitação, comparamos a pose visível com poses anteriores. No resgate, experimentamos percursos a partir do mesmo instante e acompanhamos as alturas dos monstros pela imagem. Isso permite medidas precisas. As vitórias **não estimam a dificuldade para uma pessoa**. O áudio ficou sem saída. Ouvintes podem avaliar música e sinais sonoros separadamente. As conclusões sobre narrativa terminam na chegada à clareira. As lembranças do julgamento posterior vêm dos [depoimentos](../narrativa/README.md).

| Atração | Cobertura confirmada | Evidências principais |
| --- | --- | --- |
| Corrida dos quatro | Três apostas consecutivas com resultado, mais apostas alternativas com prêmio | `raceIntro4`, `race12`, `race22`, `race32`, `race41`, `race61` |
| Gongo de força | Três vitórias com tempos distintos, varredura de acertos e erros | `bellOwner1`, `gongA`, `bell73`, `bell75`, `bell78` |
| Treino contra Gatto | Três lutas vencidas, duas com Crono sozinho e uma com Marle | `robotHello2`, `robotCombat`, `robotMoney`, `robot2Money`, `G3end` |
| Disputa de bebidas | Três vitórias seguidas, derrotas com zero e seis, mais dez vitórias para financiar o passeio | `sodaLost2`, `drinkWin` (seis, derrota), `drinkFast`, `drinkFast2`, `drinkFast3`, `earned80` |
| Tenda de 10 fichas | Quatro identificações corretas, dois nomes pedidos, erro e prêmio de repetição | `tenWin1`, `tenBresult`, `tenCresult`, `tenDtarget`, `tenDresult`, `tenDresult2` |
| Tenda de 40 fichas | Três imitações completas com atrasos diferentes e uma quarta sequência em outra visita | `reactR`, `react2`, `react3`, `winDual` |
| Tenda de 80 fichas | Três resgates completos, pelos dois lados e com a luz azul. Quarto resgate na rota dos três presentes | `rescue1`, `rescue2`, `rescue3`, `allPrize` |
| Dança livre | Três sequências, incluindo os quatro comandos em ordens e ritmos distintos | `danceRoundX`, `danceRoundY`, `danceRoundL`, `danceRoundR`, `danceRound2`, `danceRound3` |
| Máquina de Lucca | Três travessias de Crono. Marle se voluntaria em uma rota separada após a primeira travessia | `telePass`, `teleRepeat2`, `teleRepeat3`, `marTele`, `gateE`, `leap6` |

O acompanhamento do gato, a refeição, o pingente, a espera pelos doces, as lojas e as conversas têm registros próprios. São situações de exploração ou história. As sete atrações com resultado ocupam as sete primeiras linhas.

## A chegada é uma escolha de caminho

No quadro `entrada`, a copa dos dois lados enquadra os toldos ao norte. Andar até eles revela a fonte e os balões. Um morador dá as boas-vindas enquanto o circuito dos corredores está acontecendo. A imagem já oferece uma escolha antes de o jogador ler uma regra. A escadaria central conduz ao sino, ao encontro com Marle e, depois, à máquina. Desvios laterais terminam em espaços próprios. A clareira do Gatto tem uma faixa de grama e árvores que cercam o ringue. Na dança, o piso muda para madeira. Na tenda, o espaço escurece e duas tochas iluminam a entrada dos participantes. Esses lugares têm limites visíveis e se distinguem pela forma em que se pode agir.

A primeira visita rendeu uma pequena confusão útil. O gato coube entre um toldo e a borda de uma bancada. Primeiro tentamos falar com ele de uma faixa paralela. Aproximar pela mesma altura resolveu. Atravessar a praça com o animal atrás exigiu atenção nas curvas entre bandeirolas e escadas. Em `kitReturn` ele alcançou a menina do outro lado. Ela reconheceu o reencontro e Marle comentou o gesto em `kitEnd`. O passeio ensinou onde fica cada ala. Para Lunavale, preservar essa distância entre quem precisa de ajuda e quem pode ajudar. Ensaiar a travessia com o seguidor e garantir que ele contorne o obstáculo. Se a trilha some atrás da banca, fazê-lo reaparecer caminhando pela abertura mais próxima.

## Sete maneiras de dar uma regra ao jogador

### A corrida já está acontecendo

O locutor informa o vencedor anterior e pergunta se queremos apostar. Os quatro nomes aparecem juntos. Uma espectadora fala da concentração dos competidores. Um senhor recomenda Duarte. Os quatro aguardam alinhados e correm pelo pátio. Pedir o resultado cedo devolve uma fala de espera. Voltar depois permite descobrir o resultado e iniciar outra aposta no mesmo balcão. Testamos o comando de conversa junto a cada corredor alinhado (`runner0` a `runner3`). Nenhuma caixa de fala abriu. A função deles é correr. O locutor e os espectadores falam por eles.

Nas três apostas seguidas, escolhemos o primeiro, o quarto e o terceiro competidor. Venceram o quarto, o terceiro e o quarto. Em um retorno à terceira escolha, o quarto rendeu vinte fichas. Em outro teste, acertamos o terceiro. O resultado observado depende do momento e do percurso. A amostra não estabelece probabilidades nem permite concluir que barrar fisicamente um competidor altera o vencedor. A primeira consulta com resultado registrada ocorreu cerca de 36 segundos depois da tela de escolha, incluindo os intervalos entre consultas.

**Aplicação.** Uma regata pode estar visível da margem durante a conversa. O barquinho deve chegar ao destino que a trajetória anuncia. Quem só observa consegue apontar o vencedor antes da fala de encerramento. A fila de espera pode ser tempo para descobrir uma conversa ou observar o vento.

### O gongo cabe em duas pressões

O anfitrião explica que devemos apertar A no gongo e outra vez quando estivermos mais longe. Crono recua por conta própria. A distância é o indicador. A segunda pressão manda o peso subir pela escala. Uma posição ruim produz um resultado baixo. A fala de sucesso anuncia uma ficha de prata. A entrada custa apenas o tempo de observar a oscilação.

Fizemos uma varredura a partir da mesma posição. O primeiro A durou três quadros. Esperamos de 65 a 89 quadros antes do segundo A, testando cada inteiro. A mensagem de prêmio apareceu entre 73 e 78 de espera, inclusive. As três amostras preservadas usam 73, 75 e 78. São seis quadros consecutivos, aproximadamente 100 ms no primeiro recuo desse ensaio. Chegar perto do topo e perder foi fácil. A ausência da mensagem ajudou a distinguir um quase acerto de uma vitória.

**Aplicação.** A fita no mastro ou a borda que se enche de caldo podem ensinar o momento de agir. Preservar uma faixa de resultado aceitável larga e uma marca de excelência mais estreita. Mostrá-las pela forma e pelo movimento. Quem erra cedo deve enxergar que o recipiente ainda está vazio.

### O robô vende a própria derrota

Uma menina na entrada da clareira explica quem construiu o robô e por que treinar com ele. Gatto canta o próprio nome e o prêmio de quinze fichas antes da luta. O cenário permanece reconhecível ao passar para o combate, com a interface sobre a mesma grama. Ao perder, ele canta de novo e entrega as fichas. Sair da clareira e voltar reabre o treino. Nas primeiras duas vitórias controlamos apenas Crono. Na terceira, Marle estava no grupo. A rota de fichas confirmou a soma das três vitórias.

**Aplicação.** Em Lunavale, dar o convite ao morador que conhece o objeto. Ao terminar, o mesmo personagem reconhece o que acabou de acontecer. A resposta pode ser uma careta de quem tomou um caldo muito quente ou um golpe de colher na borda da panela. Isso dá um desfecho mesmo quando o jogador já possui o prêmio.

### As bebidas mostram a contagem no balcão

O competidor anuncia uma disputa de velocidade. As bebidas ocupam lugares concretos na mesa. Deixar o comando parado terminou com zero. Uma tentativa mais lenta acabou em seis e o competidor provocou Crono. No ritmo mais rápido, a resposta anunciou cinco fichas. Marle ainda fez uma observação sobre o espírito esportivo. Três vitórias seguidas somaram quinze. Depois usamos a mesma banca para ganhar mais cinquenta. O teste usa um pulso de um quadro seguido de quatro soltos, aproximadamente doze ativações por segundo durante o envio, incluindo trechos fora da janela de contagem. Esse valor descreve a entrada bem-sucedida e não define o mínimo para ganhar.

**Aplicação.** O progresso fica mais compreensível quando cada ação deixa um objeto no lugar correspondente. Para a triagem do correio, o envelope entra fisicamente na bolsa. As mãos do carteiro carimbam a última peça. Evitar exigir pressões repetidas em alta velocidade. Um toque ou comando remapeado deve bastar para confirmar cada entrega.

### Dez fichas compram atenção

Os três soldados entram, cada um se apresenta avançando um passo e voltando à fila. O anfitrião pede um nome. A fila se embaralha. Para responder, Crono anda até o soldado e fala com ele. A posição do corpo é a escolha. No primeiro percurso encontramos Vitor no meio. Em outra visita foi preciso achar Pedro à direita. Escolher o soldado errado encerrou a tentativa. A primeira vitória entregou um boneco para o quarto. Uma vitória posterior na mesma rota anunciou ração para o gato. O objeto único conserva seu valor, e a repetição tem outra finalidade.

**Aplicação.** A primeira carta pode sair da mão de Baltazar já orientada para a bolsa de exemplo. Recolher a carta errada deve produzir um retorno visível da aba e revelar a marca por dentro. Depois da primeira edição, mudar o conjunto de remetentes e preservar o carimbo que o jogador já ganhou.

### Quarenta fichas compram um dueto

Mestre e jogador ocupam a mesma coluna em alturas diferentes. Isso permite comparar a forma dos braços sem desviar o olhar para um painel. A regra usa os dois braços, a risada e a surpresa. Há uma preparação e uma autorização para começar. As letras da tradução se confundem quando lidas em tamanho nativo. A postura dos personagens permitiu distinguir os comandos de fato. L e R levantam os braços, Y produz a risada e A a surpresa. A aceleração é a principal mudança de dificuldade.

Uma vitória teve 22 gestos visíveis. Amostramos a imagem a cada três quadros. Depois da preparação longa, o intervalo entre poses passou de cerca de 204 para 138 e finalmente 78 quadros, ou aproximadamente 3,4 s, 2,3 s e 1,3 s. As passagens breves pela postura de descanso distinguem duas repetições do mesmo gesto. Segurar um botão continuamente atravessou a mudança de sinal e falhou. Responder uma vez por gesto funcionou com atrasos de 15, 27 e 42 quadros após o sinal reconhecido. Uma quarta vitória em outro percurso trouxe uma sequência diferente. A primeira vitória envia um clone para casa. Um erro leva de volta à frente da tenda. Não medimos toda a janela válida de cada gesto.

**Aplicação.** Na cantoria, mostrar a mão fechada durante a pausa. Repetir duas pedras iguais precisa resultar em dois movimentos separados. Na primeira rodada, permitir ouvir ou ver o exemplo de novo. A composição criada deve ser apresentada por um morador após o jogador confirmar. Na tela de controles, indicar o botão efetivamente remapeado de cada comando.

### Oitenta fichas compram um problema com duas soluções

Três monstros avançam em faixas paralelas. Marle está suspensa perto da chama. As pedras no chão correspondem às três faixas. É preciso ficar diante de uma, olhar para cima e acioná-la. O projétil viaja e o monstro recua com rotação. Quando a pedra está longe, a faixa fica momentaneamente sem ela. Enquanto isso, as outras continuam avançando. A segunda instrução explica que tocar a luz azul à esquerda ajuda a manter a refém longe do fogo. O cenário apresenta duas prioridades simultâneas, cada qual com uma resposta física.

Focar só uma faixa deixou as outras chegarem ao personagem. Um percurso bem-sucedido começou no meio, visitou a direita, cruzou à esquerda e alternou as primeiras pressões antes de concentrar as últimas na faixa restante. O percurso espelhado também venceu. No terceiro, fomos até a luz, acionamos e vimos Marle subir enquanto a última faixa ainda exigia atenção. Voltar à pedra resolveu o resgate. Nas rotas diretas o conjunto principal de ações durou cerca de oito segundos. A rota de recuperação levou mais tempo e continuou viável. O prêmio é um gato. A mesma tenda oferece três experiências bem diferentes em um único espaço pequeno.

**Aplicação.** No lago, uma enseada protegida pode servir para recuperar o controle depois de uma rajada. Na cozinha, antes de entregar a tigela, permitir voltar o excesso à panela. A recuperação faz parte da habilidade. Mostrar a água abrigada e a altura do caldo após a correção. O jogador deve entender o que aconteceu mesmo sem texto ou som.

## As conversas formam um percurso

O inventário abaixo cobre os interlocutores encontrados nos espaços acessíveis da feira inicial. Fomos até os dois lados da praça e falamos separadamente com figuras parecidas. Também acionamos os quatro músicos e dançarinos. O registro de pessoas é organizado por posição e função para permitir conferir quem foi abordado. Falas compartilhadas continuam identificadas por quadro. Figuras sem caixa de fala própria aparecem como tal. Esse levantamento cobre a visita inicial, sem afirmar que esgota variações de diálogo de toda a campanha.

| Lugar e pessoas | O que se descobre ao falar ou voltar | Quadros |
| --- | --- | --- |
| Entrada, anfitrião | Dá o nome da feira. Os toldos emolduram a fala. | `guia1` |
| Fonte, moradora oeste e moradora leste | Uma nomeia a praça e atribui felicidade ao toque do sino. A outra teme a próxima invenção de Lucca. Com Marle, a conversa passa a indicar que a máquina ficou pronta. Marle propõe ir. | `fonteO1`, `fonteO2`, `fonteL1`, `fonteL2`, `goC`, `goD` |
| Oeste e pé da escada, dois contadores da história local | Um lembra os danos da guerra de quatrocentos anos atrás. O outro lembra a vitória. Cada fala dá um sentido diferente à mesma comemoração. | `westChild1`, `stairs1` |
| Bancas, vendedor de roupas e vendedor de suprimentos | A compra compara valor e função. Compramos um quimono por 300 G e um tônico por 10 G. O tônico informa recuperar 50 HP. | `shop12`, `armbuy`, `shop22`, `potbuy` |
| Banca de Melquior, cliente e ferreiro | A cliente comenta o interesse dele por raridades. Ele vende equipamentos de 350 G e 4.000 G, conta onde mora e, ao ver Marle, pede ajuda para comprar o pingente. A conversa continua depois de fechar a loja. | `northLady1`, `northGuy4`, `melbye2`, `me6`, `melRefuse` |
| Corrida, espectadora oeste, senhor leste, locutor e quatro corredores | A primeira observa a corrida. O segundo sugere um favorito. O locutor acompanha o resultado e aceita a aposta. Os quatro competidores alinhados responderam com movimento, sem fala ao comando. | `westGirl1`, `raceEast1`, `raceIntro2`, `raceIntro4`, `runner0` a `runner3` |
| Gongo e entrada da tenda, dois anfitriões | O primeiro dá a regra de ação. O segundo informa quantas fichas temos e onde gastá-las. Visitamos o mesmo contador com zero e com oitenta. | `bellOwner1`, `tentKid1`, `silver80` |
| Dentro da tenda, mestre e três soldados | O mestre recebe, pergunta o valor da aposta, explica a brincadeira e entrega o resultado. Vitor, Lucas e Pedro se nomeiam em cena. O clone atua sem diálogo próprio. | `tentMenu`, `tent10Act1`, `ten2`, `ten3`, `tenTry`, `tenDperson2` |
| Sino, Marle | Colisão, preocupação, perda do objeto, procura, devolução e pedido de companhia. A pergunta sobre acompanhá-la chega depois de uma razão pessoal para fazê-la. | `collision`, `marleP`, `marleQ`, `marleTalk`, `pendGet`, `ret2`, `ret3`, `ret4` |
| Passagem norte, duas pessoas bloqueando o acesso e pessoa da banca de doces | Os dois explicam que a montagem está em andamento. A conversa da banca oferece fofoca sobre o rei e a filha. Na passagem liberada, Marle quer escolher doces. Esperar permite a escolha e o agradecimento. Ao tentar sair cedo, ela pede um instante. | `guardL1`, `guardR1`, `gossipSel`, `gossipA`, `cu2`, `drag5`, `candy3`, `candy4`, `candyThanks` |
| Câmbio, negociante | Informa o saldo e propõe trocar dez fichas por 50 G. Mantivemos as fichas para a tenda. | `silverTrader1`, `silverTrader2` |
| Ala oeste, dono do almoço, menina da clareira e Gatto | A fala do dono situa a refeição. Testamos pegar a comida numa rota alternativa e ouvimos a provocação de Marle. A menina convida ao treino de Lucca. O robô se apresenta e admite a derrota cantando. | `ownerLunch3`, `eat1`, `marleFood3`, `gatoGirl1`, `robotHello2`, `robotMoney` |
| Ala leste, menina do gato e competidor das bebidas | A menina reconhece a chegada do gato. Marle reage de outro jeito conforme ajudamos a menina ou tomamos as bebidas. | `lostCat1`, `kitReturn`, `kitEnd`, `sodaIntro1`, `marleWin` |
| Tablado, quatro espectadores | Uma pessoa se sente rejuvenescida, outra gosta da dança pré-histórica, outra explica os botões, a quarta brinca com o dinheiro da prefeitura. Há espaço para alegria e para quem resmunga. | `danceLeft1`, `danceMain1`, `danceR11`, `danceR21` |
| Tablado, dois dançarinos e dois percussionistas | Os quatro dizem a mesma expressão. As poses e os instrumentos carregam a diferença entre seus papéis. Crono pode participar sem pontuação ou passagem obrigatória. | `performerL1`, `performerR1`, `drummerL1`, `drummerR1`, `danceRound3` |
| Apresentação, três espectadores | Duas pessoas comentam os óculos de Lucca. A terceira desconfia da capacidade dela. Depois do sucesso, uma continua fixada nos óculos, outra se espanta e a cética concede que às vezes a invenção funciona. | `aud1`, `aud2`, `aud3`, `postLeft`, `postFar`, `postR` |
| Apresentação, Taban, Lucca e Marle | O pai chama voluntários. Lucca pede um favor a Crono. Marle observa e depois quer experimentar. As conversas pós-demonstração diferem entre pai, filha e público. | `tabanTalk`, `lu3`, `lu4`, `postT`, `postLu`, `marTele` |

## Quando o passeio vira história

**O primeiro objeto passa pela mão antes de ganhar importância.** O choque entre os dois personagens derruba o pingente. Falar com Marle antes de buscá-lo faz a perda existir para uma pessoa concreta. Ela sente que está deslocada e pede companhia. A feira oferece oportunidades para conhecer seu humor enquanto ainda se pode andar livremente. O ferreiro reconhece algo valioso no pingente. A banca de fofoca alude à filha do rei. As falas sustentam a curiosidade sem antecipar a identidade de Marle.

**A demonstração ensina uma expectativa espacial.** Taban aponta as plataformas. Lucca convida Crono. Ao subir na esquerda, vemos o personagem reaparecer na direita e a plateia comemorar. Repetimos mais duas vezes. Falar com Marle muda quem está no aparelho. Quando chega a vez dela, sabemos exatamente onde olhar. O pingente reage. O portal surge entre as plataformas e o destino esperado fica vazio. O efeito dramático depende de termos visto a demonstração funcionar.

**O público altera a intimidade da cena.** Antes do acidente ouvimos piadas sobre os óculos. Depois, Taban dispensa o público e os espectadores caminham pela saída. O espaço que tinha plateia fica aberto. O pai pergunta onde Marle foi parar e Lucca associa o ocorrido ao objeto. Recuperamos o controle. Levar Crono até o pingente transforma a decisão de seguir Marle em uma ação no cenário. Em `leap6`, a composição já mudou para uma clareira isolada. O mesmo percurso que começou entre toldos e curiosos termina com uma pessoa sozinha.

**Proposta para o Correio de Volta.** Uma entrega pública de exemplo ensina que o envelope desaparece dentro da bolsa escolhida. Depois da brincadeira, uma folha pessoal permanece na mesa. Essa diferença basta para introduzir a mensagem que o protagonista deixou sem enviar no ônibus. Mostrar o destinatário antes de confirmar. Dar espaço para guardar a folha. Célia só pode recordar uma mensagem que efetivamente recebeu. O visitante que pulou o filme deve entender a situação por uma frase curta. A escolha conserva seu sentido se o jogador preferir passar pela feira sem fazer a triagem.

## Prêmios, dinheiro e o dia seguinte

A primeira bolsa de oitenta fichas veio de uma corrida premiada (20), três vitórias no robô (45) e três nas bebidas (15). O anfitrião confirmou o total em `silver80`. Para uma rota contínua de presentes, gastamos 10 e 40, restando 30. Ganhamos mais 50 nas bebidas e verificamos o saldo de 80 em `earned80`. O resgate entregou o terceiro presente em `allPrize`. A soma das entradas pagas foi 130. Repetir o percurso mais eficiente funcionou, mas as últimas bebidas já tinham pouca novidade. Esse é um custo real de exigir fichas para conhecer todas as atrações.

No quarto inicial (`roomBefore`) havia uma mesa, uma cama, uma janela e espaço no chão. Em `roomAll`, o boneco pequeno está ao lado da cama e o clone junto à mesa. Em `clone1`, `clone2` e `clone3`, três interações alteram sua pose. Em `catsLook`, dois gatos aparecem no térreo. A novidade entra na rotina da casa. A inspeção confirmou a persistência ao mudar de lugar durante a mesma partida. Não foi feito um ciclo de salvar e carregar dentro do jogo de referência.

**Em Lunavale**, dar uma lembrança pela primeira participação concluída, anunciar o preço de uma peça exclusiva na banca e propor uma variação ao voltar. Evitar exigir que se vença a brincadeira mais rentável dez vezes para experimentar outra. O objeto doméstico precisa ter lugar, tamanho legível e uma ação concreta. Testar a visita à casa após sair, dormir e carregar novamente, incluindo o caso de quem jamais compareceu.

## Cinco aplicações para prototipar

São propostas para a revisão conjunta com o [roteiro](../narrativa/README.md). A implementação e os critérios definitivos pertencem à etapa seguinte.

| Festa | Gesto e retorno visível | Dificuldade e recuperação | O que verificar no piloto |
| --- | --- | --- | --- |
| Correio de Volta | Escolher a bolsa por um símbolo de telha, folha ou barco. A aba abre, o envelope some dentro dela e o carimbo de Téo aparece no verso do último postal. | Primeiro exemplo sem prazo. Em caso de engano a aba revela a marca e devolve a carta. A decisão íntima sobre Célia acontece a sós. | Uma pessoa que só joga a triagem recebe uma lembrança pública. Guardar a carta continua privado. Entregar resulta em fala apropriada de Célia no dia seguinte. A marca continua distinguível em escala de cinza. |
| Varal das Estampas | Posicionar uma folha sobre o pano dobrado, pressionar e desdobrar. A estampa espelhada preserva espécie e posição. | Prever a borda antes de imprimir. Reabrir e reposicionar sem custo até escolher pendurar. | Duas escolhas diferentes devem produzir dois tecidos visivelmente diferentes no varal. Na volta, o pano anterior se move com o vento. |
| Barquinhos do Remanso | Ler a fita na margem, ajustar a vela e cruzar as boias. A esteira registra a trajetória do casco. | Uma enseada abrigada oferece recuperação. Teclas em passos e arrasto contínuo precisam alcançar os mesmos limites. | Com a mesma rajada, duas posições de vela produzem trajetórias distinguíveis. Encalhar permite retomar. A chegada ao destino coincide com o resultado. |
| Cantoria da Pedreira | Compor três toques e uma pausa. Mara devolve a frase, incluindo o silêncio marcado pela mão fechada. | Repetir o exemplo, editar uma pedra e tocar novamente. Dois sons iguais pedem dois movimentos separados. | Sem áudio, dá para identificar cada pedra, duração e pausa. Reproduzir a composição em outra visita mantém a ordem. |
| Noite dos Caldos | Encher o recipiente escolhido e pôr o acabamento pedido. O nível acompanha a concha. | O pedido fica à vista. Corrigir o excesso antes da entrega. Um comando por passo também funciona para quem não consegue segurar o botão. | Errar a porção altera a altura e admite correção. Cada cliente recebe o recipiente que se vê na mão. Servir muda a posição ou expressão de quem esperava. |

## Reprodução independente

[O adaptador](replay.py) recomeça do ligar do console, executa a árvore de ações de [percurso.json](percurso.json) e confere cada imagem. Na execução completa, **181 imagens coincidiram pixel a pixel em 334 trechos e 149.753 quadros**. Esses quadros incluem ramificações selecionadas. Não representam duração contínua de uma visita nem incluem todas as tentativas exploratórias. Os resumos SHA-256 são dos bytes RGB em ordem de linhas, sem cabeçalho PNG. Uma divergência aponta a primeira cena afetada. O diretório contém apenas código próprio, botões e resumos de verificação. A ROM, a biblioteca nativa, os estados de emulação e as capturas da referência ficam fora do projeto.

Para repetir no ambiente correspondente, usar Python 3.10 ou posterior com Pillow, a biblioteca local confiável de Snes9x e a mesma cópia do jogo. O adaptador valida os dois arquivos antes de carregar a biblioteca. A versão registrada é a de Windows x64. O executável e os dados de Lunavale não dependem desses arquivos. A partir da pasta deste documento, os argumentos abaixo recebem caminhos locais.

```powershell
python replay.py --core "CAMINHO/snes9x_libretro.dll" --game "CAMINHO/Chrono Trigger (USA).smc"
python replay.py --core "CAMINHO/snes9x_libretro.dll" --game "CAMINHO/Chrono Trigger (USA).smc" --scene rescue3 --scene goD --images "$env:TEMP/feira-verificacao-nova"
```

A primeira execução confere todas as imagens sem gravá-las. A segunda percorre as dependências das duas cenas e grava apenas as imagens solicitadas em uma pasta nova. Cada trecho informa seu antecessor, com numeração iniciada em 1 e origem 0. `reset` preserva os pontos de restauração da pesquisa. Os botões `u d l r` são direções, `h j` são L e R, `t` é Start, `a b x y` mantêm seus nomes e `.` indica controle solto. O número indica quadros, com três por padrão. `a1*8` ativa A por um quadro e solta por quatro, oito vezes. O adaptador conserva os pontos de restauração temporariamente em memória e os descarta ao terminar.
