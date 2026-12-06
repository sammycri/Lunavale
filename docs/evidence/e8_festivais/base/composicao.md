# O que o visitante percebe antes de ler

Estudo dos enquadramentos das partidas da equipe. As [medidas](referencias.json) identificam os quadros locais por nome, dimensões e resumo criptográfico. As capturas de Stardew Valley e Chrono Trigger permanecem particulares. O [script de medição](medir_referencias.py) calcula as proporções a partir das alturas aproximadas que lemos visualmente e das posições de personagens registradas durante as partidas. Os enquadramentos dependem das configurações usadas nessas sessões.

## Três chegadas

| Amostra | Altura visível do protagonista | Primeira informação que orienta o olhar |
| --- | ---: | --- |
| Stardew Valley, chegada à Festa do Ovo | Cerca de 116 px em 720 px, 16% | O caminho horizontal termina visualmente na loja de Pierre. Faixas verticais verdes e azuis, bandeirinhas e barris entram no quadro antes da multidão. Os objetos estão ao lado da via e a passagem continua livre. |
| Chrono Trigger, pátio inferior da Feira do Milênio | Cerca de 32 px em 224 px, 14% | Duas copas fecham a parte baixa. O chão de pedra abre no meio. No alto, duas bancas de toldos diferentes indicam para onde andar. A fonte e o balão aparecem ao subir outro pouco. |
| Lunavale, na mesa da Feira do Retorno | Cerca de 47 px em 540 px, 9% | A mesa de distribuição tem 58 px de largura. A câmera mostra várias fachadas, placas e o poço. A banca permanece menor que esses marcos. O rótulo só aparece num raio de 62 px e desaparece quando cruza o corpo do personagem. |

O ponto de comparação em Lunavale é mais favorável à leitura, pois o personagem já chegou à mesa. Mesmo assim, o próprio corpo pode esconder as cestas. Na rota da estrada o visitante ainda precisa atravessar cerca de 626 px na horizontal, equivalentes a mais de treze alturas do protagonista. A mesa tem menos de duas células de largura. Uma pista de chegada deve apontar o caminho, e a banca precisa de uma silhueta que continue visível quando alguém está diante dela.

## Por que a distribuição muda a experiência

**Stardew Valley.** Na abertura da Festa do Ovo, 20 dos 29 moradores têm outro morador a até duas células de distância, medindo o centro dos pés. A mediana de distância ao vizinho é 1,41 célula. Na Feira do Vale, há 30 moradores e seis animais. Excluindo os animais, dez dos trinta têm outro a até duas células, com mediana de 2,93 células. São dois arranjos diferentes até dentro da mesma praça. Na primeira festa, as pessoas e as mesas dão a impressão de almoço coletivo. Na segunda, a atenção se reparte entre atrações. A tenda listrada anuncia a loja, a barra vertical anuncia o teste de força e as grelhas alinhadas dão sentido à área de refeição. A madeira e o tecido unem esses elementos. O jogador pode distinguir o que fazer em cada posto.

**Chrono Trigger.** O pátio inferior concentra comércio, fonte e circulação dos corredores. A escadaria muda a altura, o campo de visão e os acontecimentos. O encontro com Marle ocupa o centro do percurso elevado, as outras atividades se oferecem pelas laterais. A arena do robô tem uma abertura entre as árvores e uma clareira gramada. O palco das danças ocupa um nicho entre copas e tem piso de madeira. As bordas permitem reconhecer onde começa uma atividade. O tecido das bancas muda de cor, mas a estrutura de madeira mantém a identidade da feira. Os corredores e a dança sustentam o caráter do encontro mesmo quando nenhum texto está aberto. Esta leitura é visual, pois a primeira sessão do emulador não teve saída de áudio.

**Lunavale.** A [praça](paisagem/town-dia-mapa.webp) oferece espaço aberto e várias faces de comércio. O [lago](paisagem/lake-dia-mapa.webp) tem uma linha de costa e o [brejo](paisagem/marsh-dia-mapa.webp), uma passarela com mudança de direção. O terreno já oferece três modos distintos de entrar em cena. A roupa da banca, os grupos e os movimentos podem explorar essas linhas. A posição inicial de um visitante na margem oeste pede uma pista no primeiro quadro, e outra ao se aproximar da atividade pela rua principal.

## Ensaios propostos para a direção de arte

| Achado | Aplicação a verificar no piloto |
| --- | --- |
| A entrada anuncia o caráter da festa | Um pequeno sinal feito do mesmo material da banca aparece na entrada da região. O percurso tem continuidade até o posto. A direção permanece correta a partir de cada acesso. |
| Cada atividade tem sua silhueta | Ensaiar cobertura de 3 a 5 células de largura e altura suficiente para aparecer acima de um visitante. Ajustar segundo a vista real. Fotografar de longe e ao lado de um morador. |
| Os grupos têm algo em comum | Um anfitrião executa um gesto legível. Um segundo morador observa ou espera perto da ação. O vendedor fica junto à mercadoria. Conferir que se pode chegar à frente e ao lado e que E seleciona a pessoa ou o objeto pretendido. |
| A animação comunica a ação | Uma carta atravessa a abertura da caixa, a bainha de um tecido levanta, a vela reage ao vento, a pedra vibra ou a concha toca o caldo. Um único gesto bem localizado pode orientar a atenção sem piscar toda a cena. |
| O chão separa o encontro do caminho | Apoiar os objetos em bases que acompanhem o lugar. Reservar espaço para o visitante. Ordenar pela base, ocultar a silhueta com suavidade e evitar que a mesa cubra alguém que se aproxima pela frente. |
| As pessoas reconhecem o que aconteceu | Registrar duas imagens do mesmo lugar antes e depois da atividade, além da reação de um morador. A alteração precisa refletir uma escolha do visitante. |

As alturas acima orientam o tamanho dos objetos de festa. A câmera geral de Lunavale tem regras próprias para o corpo, o HUD e as bordas. Antes de mudar o enquadramento do mundo inteiro, ensaiar uma cena próxima para a brincadeira e avaliar se a escala da banca resolve a leitura durante a caminhada.
