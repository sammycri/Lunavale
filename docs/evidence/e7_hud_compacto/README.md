# HUD de toque na Casa do Recomeço

Na partida nova em 640 × 360, com margens de 42, 22, 38 e 22 pixels, o espaço útil mede 560 × 316. Antes, Mochila atravessava a placa com o nome da casa, Pausa cobria o saldo, e o analógico e a esquiva ficavam por cima de slots da barra rápida. Apontar para o computador com o personagem no meio da sala reduzia a opacidade do aviso a 22%. [Captura original](../e7_implementacao_comparativo/computador-touch-640.png)

O HUD usa os retângulos do próprio adaptador de toque para reservar o espaço das placas e da barra. O aviso mantém contraste integral e fica acima dos slots mesmo quando quebra em duas linhas. Os três comandos de navegação, o analógico e os botões de ação mantêm a posição original. [Mesma interação depois da alteração](computador-depois.png)

O percurso usa a cena de distribuição, entra na casa, tenta ligar o computador de longe, aproxima-se e conclui a lembrança com o controle de entrada do jogo. A verificação compara os retângulos dos comandos com as placas, a barra e o aviso. Confere também opacidade e acesso por teclado, mouse e toque, inclusive depois de continuar pelo título. A captura veio de uma tela X11 privada. [Percurso executável](../../../tests/test_e2_opening_story.gd) · [Disposição do HUD](../../../scripts/interface.gd)

As regressões exercitaram 197 verificações de toque, incluindo perda e recuperação de foco e entrega de eventos ao menu. A câmera passou por 32 travessias de bordas, 32 cantos e 16 interiores ou galerias em janelas de diferentes proporções. A pescaria passou as 11.051 verificações de espera, perda, fisgada, cancelamento e temporização. A observação em aparelho e com jogadores tem cartões próprios na E7.

