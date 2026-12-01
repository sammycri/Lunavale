# Lunavale — Campanha, missões e cenas

**Estado:** roteiro de produção. A história base permanece intacta. A sequência abaixo define uma campanha compacta completa do retorno ao epílogo; não afirma que rotinas, cenas encenadas, festivais e todos os arcos já foram implementados. Os dados executáveis iniciais ficam em `scripts/content.gd`; condições e mecânicas precisam ser verificadas no jogo.

## Estrutura dramática

Prólogo: o protagonista perde a carreira e confunde falta de utilidade comercial com falta de valor pessoal. Ato I, marcos 1–4: casa, colheita, vizinhos e Rony fazem o retorno deixar de ser provisório. Ato II, 5–8: minas, vilas e pet convertem lendas em responsabilidade concreta. Ato III, 9–13: restaurar Clóvis exige cuidado de várias pessoas e abre três santuários. Ato IV, 14–17: a herança é compreendida, a comunidade se prepara e o Núcleo é estabilizado. Epílogo, 18: o protagonista escolhe permanecer sem renunciar à tecnologia.

A campanha compacta usa um caminho principal legível. No jogo completo os três santuários podem ser investigados em qualquer ordem depois do despertar de Clóvis; o diário reúne os três selos antes da revelação familiar. A expansão dessa ramificação não altera as condições únicas da primeira implementação.

## Convenção de progresso e prevenção de bloqueios

Cada marco recebe um ID persistente e uma condição única. Eventos anteriores contam retroativamente quando fizer sentido: colher, alcançar piso, reunir item. Conversas dramáticas que dependem de contexto continuam disponíveis ao chegar ao marco correto. Entrega de recursos usa uma transação única; salvar depois da entrega não pode cobrar outra vez ao carregar.

Itens narrativos são flags ou objetos protegidos sem valor de venda. Recusar ajuda não destrói a oportunidade. Falhar em combate resgata o jogador à vila, conserva marcos, pet e itens-chave. Comida comunitária básica pode ser obtida novamente; sementes, minerais e fibras renovam; equipamento inicial não quebra permanentemente. A história nunca exige sorte na geração procedural. Elevadores dos pisos 4 e 8 permanecem abertos depois de conquistados; retirar-se do Núcleo preserva os selos e permite nova tentativa.

O diário deve escrever “Fale com Célia na praça” em vez de “Investigue a vila”, exibir contadores em objetivos quantitativos e orientar o caminho no mapa. O jogador pode pular texto ou rever cenas sem alterar resultados. Tempo não avança durante diálogos.

## Os 18 marcos

Quantidades abaixo são referência de balanceamento do roteiro; o diário executável precisa refletir os valores realmente usados pelo controlador. Caso se alterem custos, atualizar dados, diário e testes juntos.

Custos da integração compacta: acolher Lume consome **6 madeiras e 1 peixe**; fabricar uma engrenagem exige **3 ferros e 2 madeiras**; reparar Clóvis exige **4 cristais, 4 ferros, 6 fibras, 1 engrenagem, 1 selo da casa e 1 peça do computador**. Os santuários usam **3 nabos e 2 flores** (Folhas), **2 peixes** (Águas) e **1 engrenagem e 2 cristais** (Ecos). O mutirão usa **3 ensopados**. Peixes comuns devem estar disponíveis por compra para que a precisão do minigame não seja obrigatória. Os custos fazem parte da primeira representação funcional; os puzzles detalhados abaixo são alvo posterior de produção.

| ID / condição | Título e ação | Dependência e recompensa | Recuperação |
|---|---|---|---|
| q01 / return | **A porta ainda conhece você.** Falar com Célia e entrar na propriedade | Nova partida → ferramentas, sementes, cama, diário | Célia atendível na praça; kit inicial permanente |
| q02 / harvest | **Terra que espera.** Plantar, regar e colher três nabos | q01 → receita básica e venda liberada | Nilo doa sementes de recuperação se estoque e saldo acabarem; planta não bloqueada por estação na campanha compacta |
| q03 / rumors | **Ecos na praça.** Ouvir Iara e Bento sobre lago e cristais | q02 → Bosque destacado, primeira arma | Ambas as pistas podem ser revistas; arma inicial não é vendável |
| q04 / rony | **O cavaleiro do brejo.** Encontrar Rony após rastros no Bosque | q03 → aliança, entrada da mina | Cena pode ocorrer sem clima aleatório; Rony retorna ao marco do brejo |
| q05 / mine1 | **Aurora aberta.** Entrar no primeiro piso e aprender retirada | q04 → mapa inicial, mineração | Escada de saída sempre alcançável |
| q06 / mine4 | **Luz sob a pedra.** Alcançar piso 4 e ativar elevador | q05 → atalho, cristal identificado, pedido de Ema | Retirada não fecha elevador; minério comum suficiente antes da trava |
| q07 / pet | **Uma casa que espera passos.** Visitar Ema e cuidar de Lume na casa secundária | q06 → pet, descanso, selo da casa | Cuidado não depende de peixe de minigame; pet pode ficar em casa sem impedir progresso |
| q08 / mine8 | **A câmara azul.** Alcançar o piso 8, vencer o guardião e enviar Clóvis à oficina | q07 → lista de reparo e acesso ao circuito | O resgate permite retornar e retomar pelo elevador. Clóvis aguarda dormente na oficina. |
| q09 / parts | **Peças de cuidado.** Reunir cristais, ferro, fibras, selo da casa, chip do computador e ajuda de Bento | q08 → reparo pronto | Chip e selo protegidos; recursos renováveis; computador não precisa estar “funcionando” |
| q10 / clovis | **Um nome ao despertar.** Falar com Clóvis reparado | q09 → tradução e santuários | Diálogo repetível; não cobrar peças novamente |
| q11 / leaves | **O que as folhas guardam.** Restaurar santuário em Verdelume com Flora | q10 → selo da Folha e memória do equilíbrio | Puzzle reseta localmente; não perde material a cada erro |
| q12 / water | **A água que retorna.** Restaurar santuário do lago com Iara e Nara | q11 → selo da Água e memória do limite | Não exigir peixe raro; caminho seguro retorna ao cais |
| q13 / echoes | **A pedra que escuta.** Restaurar santuário de Pedra Clara com Mara | q12 → selo do Eco e memória do colapso | Pistas visuais duplicam ressonância sonora |
| q14 / lineage | **Zeladores, não donos.** Ler com Clóvis e Amélia o pacto da família | q13 → acesso ao Núcleo, escolha de assumir cuidado | Sem requisito de amizade; recusar por enquanto permite conversar depois |
| q15 / meals | **A vila responde.** Preparar três ensopados para o mutirão de proteção | q14 → suprimentos da expedição, apoio comunitário | Receita sempre disponível; Dora aceita ingredientes comuns e fornece recuperação se necessário |
| q16 / mine12 | **Descida ao coração.** Chegar ao piso 12 com os três selos | q15 → ponto de preparação do Núcleo | Retirada gratuita; ponto de reinício antes do confronto |
| q17 / restore | **Cuidar é escolher.** Vencer o guardião, ligar os três condutos e estabilizar a Raiz-Mãe | q16 → Raiz-Mãe estável, retorno à vila | Vitória exige cuidado final, não matar a Raiz-Mãe; falha reinicia confronto sem refazer campanha |
| q18 / home | **O lugar de ficar.** Falar com Célia na praça e escolher permanecer | q17 → epílogo, créditos, Abismo e vida livre | Mundo continua salvo após créditos; rever final não apaga progresso |

## Cenas e diálogo principal

As falas abaixo são versões completas de referência. A primeira campanha pode usar trechos no painel de diálogo, desde que preserve causa, consequência e voz. `{nome}` representa o nome escolhido. Opções expressam atitude; nenhuma escolhe um final ruim escondido.

### Prólogo — A cadeira vazia

O pai herda de um tio um computador e passa uma tarde tentando ligá-lo com o filho. O primeiro jogo já estava instalado. Mais tarde, na praça, o menino conta a um viajante sobre o computador. No verso de um envelope, o viajante desenha a ligação pela linha telefônica. Em casa, o pai segue o desenho. O menino começa a criar seus próprios programas e parte de ônibus para estudar tecnologia na cidade.

Ao partir, o filho promete ligar aos domingos. Anos depois, já sem os pais, ainda sente vontade de lhes telefonar quando tem uma notícia boa. Ele cria uma inteligência artificial capaz de aperfeiçoar o próprio trabalho. O primeiro cliente que o dispensa agradece pelo programa. A cadeira e a tela continuam no mesmo lugar quando os contratos acabam.
**Mensagem de dona Célia**, a vizinha que foi como uma segunda mãe para ele. “A chave continua no mesmo lugar. Não precisa explicar nada, só volta pra casa”.  
**Protagonista:** “Só até eu encontrar outro caminho.”

No ônibus de volta, ele escreve uma resposta e guarda o telefone sem enviá-la. Reconhece a ponte, atravessa a porteira e encontra a chave. O jogador pode pausar, avançar ou pular o filme. A primeira caminhada na fazenda leva ao computador da família. [Montagem e legendas do prólogo](../scripts/intro_film.gd)

### q01 — A porta ainda conhece você

**Célia:** “{nome}. Você cresceu. A porta continua emperrando no mesmo lugar.”  
**Protagonista:** “Não vou ficar muito.”  
**Célia:** “Então abra as janelas. Mesmo casa de passagem precisa respirar.”  
**Protagonista, ao computador coberto:** “Você ainda está aqui.”  
**Célia:** “Seu pai dizia que você enxergava um mundo dentro dessa caixa.”

Opções: “Talvez eu precise de alguns dias.” / “Quero começar pelo terreno.” Célia responde: “Um dia de cada vez serve.”

### q02 — Terra que espera

**Nilo:** “Três nabos. Não parece muito até você perceber que eles dependem de amanhã.”  
**Protagonista:** “E não dá para acelerar?”  
**Nilo:** “Dá para cuidar melhor. É diferente.”  
**Dora, após colher:** “Você cultivou o jantar. Agora senta para provar.”

O jogo liga colheita, venda e comida sem apresentar fome como castigo moral.

### q03 — Ecos na praça

**Iara:** “Ontem as luzes subiram contra a corrente.”  
**Protagonista:** “Reflexo.”  
**Iara:** “De quê?”  
**Bento:** “E este cristal esquentou sem fogo. Pode duvidar caminhando; o Bosque fica logo ali.”  
**Protagonista:** “Eu ia só dar uma olhada.”

### q04 — O cavaleiro do brejo

**Rony:** “Afaste-se dos juncos! Sob minha guarda, ninguém será devorado antes da apresentação formal!”  
**Protagonista:** “Você é um sapo.”  
**Rony:** “Uma observação correta, porém pouco urgente.”  
**Rony, depois do perigo:** “Essas criaturas fugiram de alguma coisa. Bravura não nos dispensa de descobrir o quê.”  
**Protagonista:** “Posso ajudar?”  
**Rony:** “Comece não pisando nos ovos.”

Rony nota o símbolo da ferramenta herdada, mas não anuncia uma profecia. O jogador passa de observador irônico a parceiro.

### q05 — Aurora aberta

**Otávio:** “Marque a saída. Herói que esquece o caminho dá trabalho para todo mundo.”  
**Rony:** “Sábio costume. Entre os meus, chamamos isso de continuar vivo.”  
**Protagonista:** “Parece um bom protocolo.”

### q06 — Luz sob a pedra

**Protagonista:** “Isto não é só minério. As raízes ligam uma placa à outra.”  
**Rony:** “A terra guarda caminhos que nem eu conheço.”  
**Otávio:** “Ativei o guincho. Mistério nenhum exige subir quatro andares a pé duas vezes.”

O marco habilita atalho. A carta de Ema chega por Baltazar ou pelo diário, sem depender da rotina itinerante.

### q07 — Uma casa que espera passos

**Ema:** “Eu venho alimentar Lume. Mas ele precisa de alguém que fique um pouco.”  
**Protagonista:** “Também estou só de passagem.”  
**Ema:** “Ele não pediu uma promessa. Pediu companhia.”  
**Protagonista, ao pet:** “Não olha assim. Eu posso voltar amanhã.”

Lume se aproxima por vontade própria. Um objeto com a mesma marca da fazenda é encontrado visivelmente; pet não é requisito para detectar.

### q08 — A câmara azul

Na prévia E3, o jogador segue marcas azuladas pelo piso 8. Depois de vencer o guardião, a cápsula revela Clóvis e sua placa de unidade de mediação. O jogador solta as travas do berço, caminha até a alavanca e o envia à oficina pelo poço de serviço. A passagem de capítulo registra onde encontrá-lo. A fala de Rony abaixo é a proposta para a encenação em conjunto. [Percurso implementado](evidence/e4_bl033_camara_azul01/README.md)

**Rony:** “Não toque nessa lança de metal.”  
**Protagonista:** “É uma mão.”  
**Rony:** “Então espero que seu dono seja educado.”  
**Protagonista, lendo:** “Clóvis. Unidade de... mediação. Ele não guardava uma arma. Guardava uma conversa.”

### q09 — Peças de cuidado

**Bento:** “Consigo refazer a junta. O sinal é outra história.”  
**Protagonista:** “Preciso de uma peça simples. Tenho uma em casa.”  
**Célia, junto ao computador:** “Você tem certeza?”  
**Protagonista:** “Ele me ajudou a começar. Pode ajudar outra pessoa agora.”  
**Bento:** “Traga também fibra para isolar. Nem toda solução brilha.”

O chip serve como componente adaptado; não contém senha ancestral ou identidade mágica. O gabinete e a memória afetiva permanecem na casa.

### q10 — Um nome ao despertar

**Clóvis:** “Inicialização parcial. Há alguém precisando de ajuda?”  
**Protagonista:** “Você. A gente acabou de consertar seu braço.”  
**Clóvis:** “Entendido. Obrigado por começar comigo.”  
**Rony:** “Sou Rony, guardião dos caminhos!”  
**Clóvis:** “Então temos trabalho em comum.”  
**Protagonista:** “Você não vai perguntar qual é a sua tarefa?”  
**Clóvis:** “Prefiro perguntar do que vocês precisam.”

### q11 — O que as folhas guardam

**Flora:** “As plantas daqui não pararam de crescer. Pararam de dividir água.”  
**Clóvis:** “Um comando antigo priorizou produção. O comando continua. O motivo já acabou.”  
**Protagonista:** “Não precisamos extrair mais. Precisamos devolver a passagem.”  
**Memória:** “Antes de ordenar, observávamos.”

Na prévia E3, o arco de Verdelume leva à antiga cisterna. Clóvis explica os canais e Flora comenta a volta da água na vila. O jogador reparte o fluxo, desvia os registros para os dois canteiros e abre a veneziana. A água e a luz fazem surgir uma travessia de raízes. Do outro lado, três nabos e duas flores replantam a nascente e revelam a memória. [Percurso implementado](evidence/e4_bl035_folhas01/README.md)

### q12 — A água que retorna

**Nara:** “O lago enche aqui e some do outro lado. A comporta esqueceu que água precisa voltar.”  
**Iara:** “Não pesquei hoje. Às vezes cuidar é deixar quieto.”  
**Clóvis:** “Limite não é falha. Era parte do projeto.”  
**Memória:** “A corrente não pertencia à margem.”

Na prévia E3, o arco do Lago Sereno abre a estação de comportas quando Clóvis desperta. Pela régua de Nara, o jogador aprende a baixar a água e abrir o retorno. Quando o nível sobe, o flutuante leva ao viveiro, onde a devolução de dois peixes comuns revela a memória. A correnteza enfraquece com a abertura da comporta. Iara e Nara comentam a vazão restaurada no lago. [Percurso implementado](evidence/e4_bl036_aguas01/README.md)

### q13 — A pedra que escuta

**Mara:** “Você pode polir uma pedra até não sobrar nada para segurar.”  
**Clóvis:** “Fizeram isso com a rede. Pediram respostas até silenciar as perguntas.”  
**Protagonista:** “Eu conheço essa pressa.”  
**Memória:** “Chamamos controle de cuidado. Foi aí que deixamos de escutar.”

Na prévia E3, o arco de Pedra Clara leva a três galerias. Depois de ler as pedras, o jogador consulta a inscrição com os símbolos e a contagem dos ecos. O salão responde aos ressonadores em ordem crescente e abre o arquivo. Uma engrenagem e dois cristais recuperam a gravação do colapso. Os pulsos e o texto mostram a mesma contagem. Mara comenta os intervalos restaurados no ateliê. [Percurso implementado](evidence/e4_bl037_ecos01/README.md)

### q14 — Zeladores, não donos

**Amélia:** “O nome da sua família aparece na lista de quem mantinha os caminhos.”  
**Protagonista:** “Então tudo isso era meu destino?”  
**Clóvis:** “Não encontro essa palavra no acordo. Encontro ‘se aceitarem’.”  
**Rony:** “Nenhum juramento vale antes de ser escolhido.”  
**Protagonista:** “Quero ajudar. Mas não quero decidir por todo mundo.”  
**Amélia:** “É um começo melhor do que imagina.”

Opções: “Vamos fazer isso juntos.” / “Preciso me preparar primeiro.” A segunda opção mantém objetivo ativo sem penalidade.

Na prévia E3, Clóvis indica o pacto guardado por Amélia quando o capítulo está ativo e os três selos foram recuperados. O Diário indica onde ela está. Amélia lê a última linha e registra o nome do jogador após o aceite. A opção de adiar mantém a decisão disponível depois de salvar e recarregar. O livro de registros mostra o aceite e o Diário abre a contribuição da vila. [Percurso implementado](evidence/e3_bl028_pacto01/README.md)

### q15 — A vila responde

Na prévia E3, Dora orienta a receita na cozinha e pode separar a quantidade de nabos ou ervas que falta. A mesa recebe um ensopado por vez. As porções ficam visíveis e são salvas. A terceira põe a vila a postos e libera a escada após o piso 8. [Percurso do mutirão](evidence/e3_bl028_reencontro01/README.md)

**Dora:** “Enquanto você desce, alguém cozinha. Alguém cuida da ponte. Alguém espera.”  
**Célia:** “Não carregue a vila nas costas. Deixe a vila carregar um pedaço.”  
**Protagonista:** “Eu passei muito tempo achando que pedir ajuda diminuía o que eu fazia.”  
**Bento:** “Pois esta panela é pesada. Aproveite a descoberta.”

A instabilidade aumenta nos arredores, mas mercados, casa e pontos principais continuam seguros. O roteiro não sequestra moradores essenciais nem destrói a fazenda do jogador.

### q16 — Descida ao coração

O jogador retoma o piso 8 pelo elevador e chega ao 12 pelas escadas. Junto à saída norte, uma bancada com luz protege o preparo e reúne o recado de Rony, as pistas dos condutos de Clóvis e um atalho para a mochila. [Bancada e descida](evidence/e3_bl028_reencontro01/README.md)

**Rony:** “Estou com medo.”  
**Protagonista:** “Você?”  
**Rony:** “Naturalmente. Tenho muito que proteger.”  
**Clóvis:** “Posso confirmar: estamos acompanhados.”

Antes da arena, bancada e saída permitem rever preparo. Rony e Clóvis ajudam narrativamente e em mecanismos; se a IA de companheiros não estiver pronta, usar pontos assistidos claros em vez de fingir cooperação dinâmica.

### q17 — Cuidar é escolher

Na prévia E3, o jogador caminha pelas linhas de cobre para reconectar Escuta, Retorno e Vínculo depois da vitória. Cada conduto acende e o Diário acompanha a reconexão. A estabilização acontece ao ouvir a Raiz-Mãe de perto, e a volta usa a escadaria norte. A encenação com os companheiros e as janelas de combate abaixo fazem parte da expansão. [Percurso implementado](evidence/e4_bl033_nucleo_azul01/README.md)

**Clóvis:** “Ela recebe sinais demais. Não distingue pedido de ameaça.”  
**Protagonista:** “Então não vamos mandar que obedeça.”  
**Rony:** “Eu seguro a passagem. Devolva a voz aos caminhos.”  
**Protagonista, após estabilizar:** “Você não precisa dar conta de tudo. Nós também estamos aqui.”  
**Clóvis:** “Resposta registrada. Não em palavras.”

Combate final em tempo real: enfrentar Guardião Descompassado, reconhecer ataques telegráficos, abrir janelas seguras para reparar três condutos e impedir nova sobrecarga. A rede estabiliza ao concluir cuidado; a barra de vida pertence ao guardião corrompido, não à Raiz-Mãe. Vitória não é provar superioridade sobre uma inteligência.

### q18 — O lugar de ficar

Na prévia E3, Célia espera o registro da Raiz-Mãe e oferece a escolha de ficar. A decisão pode ser adiada. Concluir no Diário libera o Abismo, a carta de Célia e os créditos com as poses de trabalho de Dora, Rony e Clóvis. O histórico permite rever o epílogo e a carta com o progresso preservado. [Reencontro, créditos e Abismo](evidence/e3_bl028_reencontro01/README.md)

**Célia:** “Ainda é só por uns dias?”  
**Protagonista:** “Acho que vou abrir as janelas amanhã também.”  
**Rony:** “Magnífico. Estabelecerei uma patrulha que passe pela cozinha.”  
**Clóvis:** “Você criou um lar.”  
**Protagonista:** “A gente criou.”

Créditos mostram moradores em atividade, não apenas agradecimentos abstratos. O save volta à praça com a campanha concluída, atividades livres, Abismo disponível e uma carta no diário: “Não há urgência. Ainda há caminhos.”

## Missões secundárias por vila

As doze primeiras são o conjunto inicial de dados; arcos seguintes são expansão. Nenhuma impede a missão principal. Recompensas não exclusivas mantêm alternativas de equipamento. Contratos repetíveis não usam o mesmo ID de missão concluída.

| ID | Vila / pessoa | Pedido e motivação | Entrega | Recompensa proposta / habilidade |
|---|---|---|---|---|
| s01 | Lunavale / Célia | Canteiro de lembranças: plantar para reabrir a horta comunitária | 5 nabos | 100 moedas / cultivo |
| s02 | Lunavale / Bento | Cobre honesto: praticar reparos antes de comprar ferramentas novas | 6 cobre | 140 moedas / mineração |
| s03 | Bosque / Lia | Asas no caderno: comparar o desenho das asas | Entregar 3 borboletas | 130 moedas / coleta |
| s04 | Pedra Clara / Otávio | Corrimão primeiro: recuperar uma passagem de trabalhadores | 12 madeira | 160 moedas / coleta |
| s05 | Pedra Clara / Mara | Uma nota rachada: testar cristais e preservar falhas bonitas | 4 cristais | 240 moedas / mineração |
| s06 | Lago / Iara | Jantar depois da espera: peixes comuns para a cozinha | 3 peixes | 140 moedas / pesca |
| s07 | Lago / Nara | O barco que volta: amarras para atravessar em segurança | 8 fibras | 120 moedas / coleta |
| s08 | Brejo / Ema | Um canto seco: melhorar a casa secundária | 10 madeira | 130 moedas / coleta |
| s09 | Brejo / Rony | Patrulha de barriga cheia: comida para vigias adultos | 2 ensopados | 240 moedas / combate |
| s10 | Brejo / Joana | Aromas do caminho: reabastecer o posto comunitário | 5 ervas | 150 moedas / coleta |
| s11 | Verdelume / Flora | Cores de volta: propagar flores nas vilas | 5 flores | 160 moedas / cultivo |
| s12 | Verdelume / Caio | Luz entre os juncos: preparar uma aula sobre o brilho dos insetos | Entregar 3 vaga-lumes | 200 moedas / coleta |

Na prévia, os dois pedidos de insetos entregam exemplares da mochila e preservam as capturas no histórico da coleção. A ideia de observação com soltura fica como atividade de campo a desenvolver. Os 12 pedidos também concedem 25 XP da habilidade indicada. “Coleta” corresponde à habilidade Natureza.

A **Vistoria do Remanso** começa com Davi depois do esboço da maquete. O jogador anota o encaixe da passarela e a estaca no píer, retorna com o relatório e recebe 120 ouros e 24 XP de Natureza. Davi instala uma régua de cheia em cada ponto. A **Observação da praça** de Téo e a **Carta do Bosque** de Sol também deixam no Diário o aceite, o progresso e o desfecho. [Capturas e testes do BL-029](evidence/e3_bl029_remanso01/README.md)

A entrega dos cinco nabos de **Canteiro de lembranças** reabre a horta comunitária na praça. Os primeiros brotos aparecem no dia da entrega, e os canteiros crescem com a passagem dos dias. Depois de **Cobre honesto**, Bento oferece **Balde de volta ao poço**. O jogador leva a abraçadeira até o balde da praça e instala a peça para receber 80 ouros e 18 XP de Mineração. Os dois resultados ficam registrados no Diário e no cenário. [Percursos e comparativos](evidence/e3_bl029_praca01/README.md)

### Arcos de amizade — alvo completo

- **Célia, Nilo e Dora — A mesa não se põe sozinha:** horta comunitária → recolher receita de outra vila → jantar em que Célia recebe cuidado. Ganho: cozinha comunitária e decoração, sem desconto que obrigue afinidade.
- **Bento, Mara e Otávio — O valor do remendo:** reparar guincho → revisitar desabamento → exposição de ferramentas preservadas. Ganho: modificador de durabilidade opcional e abertura de galeria.
- **Iara, Nara, Gaspar e Sora — O lago que não cabe num relato:** registros contraditórios → viagem segura → escolher publicar versões lado a lado. Ganho: mapa de pesqueiros, sem “solução final” das luzes.
- **Ema, Davi e Joana — Casa de passagem:** secar um cômodo → construir passagem com espaço para anfíbios → dia de descanso compartilhado. Ganho: casa secundária melhorada e rota curta.
- **Lia, Caio e Téo — Pequenos habitantes:** caderno de silhuetas → canteiro de polinizadores → aula pública. Ganho: vitrines de observação e identificação assistida. Téo nunca precisa entrar em dungeon.
- **Flora, Inês e Sol — O espaço em branco:** localizar planta sem colher tudo → mapear trilha respeitando habitat → distribuir sementes. Ganho: viveiro e mapa anotado, mantendo áreas desconhecidas.
- **Rony — Um guardião acompanhado:** patrulha → aceitar ajuda depois de errar → fundar vigília adulta entre vilas. Ganho: broche defensivo lateral e uma cerimônia cômica, não coroação.
- **Clóvis — Memória não é ordem:** reparar sensor → perguntar quem deseja reabrir um arquivo → escolher sua própria rotina. Ganho: oficina de conservação. Recusar acesso a uma memória não reduz amizade.
- **Baltazar e Amélia — Endereço de volta:** cartas perdidas sem abrir conteúdo privado → localizar destinatários → registrar testemunhos consentidos. Ganho: correio entre vilas e álbum de comunidade.

## Dungeons e progressão narrativa

| Faixa | Função dramática | Encontráveis | Combate / conclusão |
|---|---|---|---|
| Aurora 1–3 | Aparência de mina comum | Cobre, pedra, trilhas operárias | Slimes, morcegos; inimigos ensinam distância e esquiva |
| Aurora 4 | Primeira contradição científica | Ferro, cristal, raiz metálica | Guardião leve; elevador e pista da casa |
| Aurora 5–7 | Natureza e mecanismos juntos | Ferro, cristais, ferramentas antigas | Plantas, pedra animada; ataques com aviso visual |
| Aurora 8 | A máquina que espera | Clóvis, bancada, símbolo de mediadores | Câmara segura depois do acesso; checkpoint |
| Três santuários | Equilíbrio, limite, memória | Selos protegidos, revelações | Uma ideia mecânica distinta por santuário; retorno garantido |
| Aurora 9–11 | Consequências do controle | Relíquias, cristais claros, acordos | Máquinas e guardas; preparo para janelas de estabilização |
| Aurora 12 / Núcleo | Restaurar relação | Três condutos, Raiz-Mãe | Guardião final, estabilização, retirada e nova tentativa |
| Abismo | Cuidado sem conclusão total | Recursos e relíquias procedurais | Densidade escalável, pisos de descanso, recorde persistente |

A mina narrativa mantém marcos estáveis para garantir começo, meio e fim. O Abismo escolhe salas, passagens, inimigos e minérios por seed e profundidade. Toda geração precisa validar conexão entrada-saída e existência de recursos mínimos antes de liberar o controle. Pisos especiais não dependem de gerar um chefe atrás de uma porta sem chave. Se a geração falhar, usar sala segura conectada em vez de travar ou pedir ao jogador reiniciar.

## Critérios de revisão da campanha

1. Novo save sem debug permite chegar aos créditos seguindo o diário.
2. Salvar e recarregar em cada marco mantém itens, flags, piso e objetivo coerentes.
3. Vender tudo que é vendável e ficar sem dinheiro não impede recuperar materiais comuns.
4. Todos os itens-chave permanecem recuperáveis ou protegidos; entregas não duplicam consumo.
5. Perder no piso 8, num santuário e no Núcleo permite retentar sem reiniciar campanha.
6. Objetivos de colheita e exploração feitos antes da missão contam quando apropriado.
7. A saída das três vilas distantes, da mina e do Abismo pode ser encontrada e usada.
8. O jogador pode recusar romance, evitar festivais e não vencer minigames, ainda assim concluir a história.
9. O final registra Raiz-Mãe restaurada e libera vida livre sem recolocar o mundo em emergência.
10. Relatório final separa o conteúdo realmente executado desta especificação, com limitações conhecidas.
