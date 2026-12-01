# BL-030 — Rony mostra o caminho da Aurora

Na prévia E3, a conversa de Rony oferece uma caminhada opcional enquanto o jogador procura a primeira entrada da Mina da Aurora. A escolha pode ser feita no Brejo Manso ou no abrigo. Rony percorre as mesmas saídas usadas pelo jogador e atravessa o Bosque dos Sussurros, Lunavale e Pedra Clara a pé. Quando fica muito à frente, espera e olha para o jogador. Quando o jogador passa adiante, Rony volta a alcançá-lo. Perto da mina, aponta a lanterna, os trilhos e a escadaria norte.

| Cena | Evidência |
| --- | --- |
| O convite aparece na conversa | [Convite no Brejo](01_convite.png) |
| Rony anda à frente e espera a aproximação | [Brejo Manso](02_andando_no_brejo.png) |
| As fronteiras são percorridas a pé | [Bosque](03_estrada_forest.png), [Lunavale](03_estrada_town.png), [Pedra Clara](03_estrada_stone.png) |
| Rony espera ao lado dos trilhos | [Orientação à entrada](04_a_boca_da_aurora.png) |

## Verificação

O percurso `--e3-preview --rony-escort` começa com o capítulo do encontro preparado e faz a conversa, o aceite, a desistência, o novo aceite, a caminhada e a entrada com os controles de jogo. Confirma a espera quando o jogador fica atrás, as transições físicas e a recarga durante o trajeto no Bosque e em Pedra Clara. Após a fala final, Salvar e Continuar conserva a orientação e encerra o acompanhamento. O jogador atravessa a entrada e usa a saída normal. A caminhada mantém a mochila e os requisitos de progressão da Aurora. [Percurso gráfico](percurso_grafico.txt), [percurso sem janela](percurso_sem_janela.txt), [código do teste](../../../tests/test_e3_exteriors.gd)

O ensaio com `--rony --escort-shelter` usa chuva do calendário e confirma que Rony deixa a mesa, atravessa a porta e segue pela passarela. A lista permitida de posições salvas agora inclui as três regiões de passagem de Rony. [Partida com chuva](partida_do_abrigo.txt), [regressão da rotina e dos pedidos](regressao_rony.txt), [regressão da E2](regressao_e2.txt), [regressão do save V5](regressao_save_v5.txt)

O jogo grava o dia do aceite e a posição do morador no mesmo progresso já usado pelos residentes. O jogador pode encerrar a caminhada ao falar com Rony ou entrar na mina normalmente. Rony volta à patrulha quando termina o acompanhamento. Este lote entrega Rony. A ajuda de Clóvis e as ações de Lume continuam no BL-030. [Rota e comportamento](../../../scripts/e3_rony_escort.gd)

