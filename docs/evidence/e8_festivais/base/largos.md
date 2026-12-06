# Onde cabem as festas

Analisamos espaços da campanha antes de instalar qualquer objeto. A atividade precisa ser visível do caminho, com espaço para o visitante se aproximar e espaço próprio para quem vende. Usamos as dimensões do corpo do protagonista, as áreas transitáveis, as fachadas, as portas, os recursos de coleta, os pontos de missão e as vias existentes.

O [levantamento de terreno](lugares.gd) lê a cena normal de sete exteriores e da casa da fazenda. O [estudo de posições](largos.py) compara opções em passos de 16 px. Cada opção reserva uma silhueta de 136 × 112 px para a atividade e outra de 92 × 79 px para o vendedor. A base de contato é mais estreita. A análise compara o chão antes e depois de reservar os dois apoios, mantendo conectada a área transitável principal da região. As [pranchas de estudo](largos/largos.json) têm três arranjos por lugar. O retângulo amarelo é a atividade, o azul é a banca de compras, e o ponto salmão é a posição dos pés do visitante. Esses retângulos são indicações para estudar a composição.

## O que mudou depois de testar em Godot

O [ensaio em execução](verificar_largos.gd) examina cada par na data provisória, em três anos e com seis sementes de geração de mundo. Em 90 preparações de região, cada posto recebeu uma amostra de chão de 4 em 4 px e 42 aproximações frontais para consultar a interação que o jogo ofereceria ali. Na [primeira proposta](largos_descartados.json), o chão estava livre, mas 924 das 7.560 aproximações já selecionavam uma interação. No Lago, era possível chamar a pescaria. Em Verdelume, no Brejo e em Pedra Clara, alguns recursos sazonais apareciam na frente da banca. A segunda proposta evita as áreas de coleta e se afasta da margem do cais.

Na [proposta revista](largos_em_jogo.json), as 44.460 amostras de chão exterior estavam livres e nenhuma das 7.560 aproximações selecionou outra interação. A prova foi feita **antes de instalar a estrutura** e com o mundo preparado. Ainda serão necessários os testes de caminhada, colisão, oclusão, horários, conversas e prioridades depois da integração. Um morador em deslocamento pode disputar uma interação que estava livre no ensaio.

| Região | Pés da atividade | Pés da banca | Intenção |
| --- | --- | --- | --- |
| [Lunavale](largos/town0.jpg) | (160, 496) | (320, 512) | O Correio acolhe quem chega da fazenda. Duas coberturas acompanham a rua e deixam passagem para a ferraria. |
| [Verdelume](largos/grove0.jpg) | (624, 704) | (880, 624) | O varal se estende abaixo do viveiro, com espaço para uma faixa de tecido entre os postos. A banca foi recuada 16 px em relação à prancha. |
| [Lago Sereno](largos/lake0.jpg) | (1120, 528) | (976, 608) | A oficina de barquinhos fica junto à margem. O cais e o acesso à pescaria permanecem livres. A atividade foi recuada 16 px em relação à prancha. |
| [Pedra Clara](largos/stone0.jpg) | (848, 848) | (976, 832) | Formar uma roda à direita da estrada de chegada. A cantoria pode ser ouvida antes de se alcançar a oficina. |
| [Brejo Manso](largos/marsh1.jpg) | (784, 608) | (640, 656) | Abrigar o caldeirão junto à curva da passarela, mantendo espaço para moradores em fila. |

## Um lugar para guardar as lembranças

A [visita às três versões da casa](casas.gd) encontrou um trecho de parede livre à esquerda da janela, acima da cabeceira. A parede mantém a mesma posição depois das reformas. Uma estante suspensa pode ocupar esse espaço sem criar um obstáculo no piso. Nas três casas, as 42 aproximações de cada ensaio, perto de (306, 260), estavam livres de outras interações. O retângulo proposto para o móvel inclui parte da parede, como esperado. O trecho de chão diante dele é transitável. Estudar um móvel que mostre o que o jogador ganhou e abra uma vista próxima para interagir com as peças. [Casa inicial](casas/casa_0.webp) · [Primeira reforma](casas/casa_1.webp) · [Segunda reforma](casas/casa_2.webp)

## Implicações para o desenho

Usar a mesma base física durante a preparação do dia e a abertura. A cobertura pode se desdobrar sobre a base. Separar a parte que bloqueia os pés da parte que passa diante do corpo. Reservar o caminho dos moradores no mesmo terreno usado pelo jogador. Conferir o retorno de um progresso antigo cujo personagem ficou salvo em uma posição agora ocupada. A banca de compras e a brincadeira devem responder a aproximações diferentes, inclusive se o anfitrião estiver em conversa. Um morador encarregado de uma missão urgente precisa permanecer acessível.
