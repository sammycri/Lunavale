# Pesca de boia e captura de insetos

## Pesca: observar, esperar, fisgar

A pescaria acontece na margem do mapa. A linha viaja até a água, a boia flutua e pequenos círculos mostram as beliscadas. As beliscadas movem a boia, mas nunca a escondem. Quando o peixe realmente morde, a boia desaparece debaixo da água, surge o comando de fisgar e o jogador pressiona novamente o botão da ferramenta. Há apenas uma fisgada: nenhum medidor de perseguição ou ação de segurar o botão.

O arremesso leva 0,48 segundo. Cada tentativa produz de uma a três beliscadas, separadas por espera. Toda tentativa chega a uma mordida verdadeira em menos de dez segundos. A janela de reação varia de 0,8 a 1,4 segundo conforme raridade e habilidade; subir pesca facilita a reação. Puxar antes assusta o peixe, esperar demais deixa-o escapar e cancelar recolhe a linha sem prêmio. O jogador pode tentar novamente. Sinais visuais e texto devem comunicar todos os estados sem depender de som ou de distinguir cores.

Segurar o comando desde o lançamento não fisga automaticamente. Soltar e apertar novamente é necessário. O prêmio é concedido uma única vez, apenas no estado `hooked`. A sessão controla o resultado; inventário, energia, raridade disponível e XP são responsabilidade da integração do jogo.

Também é possível lançar do cais com os pés apoiados na plataforma. O destino da boia é ajustado para água livre, nunca para cima da madeira. Iniciar pelo comando de interação da margem permite usar imediatamente a próxima pressão da ferramenta para fisgar. Soltar o botão sobre a interface não trava a pescaria. Trocar de mapa, voltar ao início ou iniciar uma nova jornada cancela a sessão; saves preservam os itens já obtidos, sem restaurar uma mordida em andamento.

## Contrato de implementação

`ValeFishingSession` (`scripts/fishing_session.gd`) é uma máquina de estados sem dependência de UI. `start(seed, skill, rarity)` prepara um cronograma determinístico e `tick(delta)` avança usando tempo real. Os estados são `casting`, `waiting`, `nibbling`, `bite`, `hooked`, `escaped` e `cancelled`. `set_reel_pressed(pressed)` filtra bordas de entrada; `reel()` é uma tentativa discreta para integrações que já filtram `just_pressed`. `cancel()` termina a atividade. `finished(success, reason)` nunca repete o resultado de uma sessão encerrada.

`snapshot()` expõe profundidade da boia, intensidade dos círculos, progresso da fase, tempo restante da mordida e dica em português. A cena principal desenha esses elementos no lago e preserva a vista do mundo. `scripts/minigame.gd` permanece apenas como visualizador opcional da mesma sessão, sem a antiga captura de insetos por medidor.

## Insetos

A rede captura diretamente no mundo, dentro de um arco à frente do personagem. Um golpe anima a rede e verifica alcance e direção. Acertar um inseto registra a espécie e concede o resultado; errar apenas termina o golpe. Nenhuma tela, teste de reflexos, barra, cursor ou minigame deve interromper a captura. A integração do arco, criaturas e registro é feita na cena principal.

## Validação

`tests/test_fishing.gd` cobre sucesso, antecipação em todas as fases, atraso, cancelamento, proteção contra prêmio duplicado, botão segurado, soltar e pressionar, deltas inválidos, determinismo e equivalência em frequências diferentes. Combinações de semente, raridade e habilidade verificam se uma reação de 500 ms ainda pode vencer a 10 atualizações por segundo e se beliscadas falsas nunca escondem a boia.

`tests/test_integration.gd` verifica teclado, mouse e controle, soltura consumida pela interface, início pelo ponto da margem, permanência na plataforma, destino da boia, transições, save/load e liberação da sessão concluída da memória.

A validação automatizada não substitui testar sensação de controle, clareza da boia, áudio, animação e legibilidade com teclado e controle em uma partida real.
