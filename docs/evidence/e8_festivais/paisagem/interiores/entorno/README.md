# A casa vista em corte

Ao entrar, a fachada dá lugar a um corte pela parede. A borda sul do piso tem espessura. Os degraus da rua seguem na direção de saída, com os mesmos materiais da fachada. A luz e o contraste caem junto ao alicerce. A rua e o canteiro que o jogador acaba de atravessar ficam visíveis, em tons suaves, entre a alvenaria e a escuridão do entorno.

![A Casa do Recomeço assentada no quintal](registro/casa.webp)

## Comparações dentro do jogo

Cada prancha começa com o mesmo cômodo já mobiliado sobre o fundo uniforme. Seguem a versão integrada na primavera, o inverno na mesma posição e a vista da primavera à noite com movimento reduzido.

| Lugar | Construção |
|---|---|
| [Casa do Recomeço](registro/farm_house.webp) | Calcário e degraus de pedra no terreiro da fazenda |
| [Forja de Bento](registro/bento_workshop.webp) | Alicerce de pedra escura junto à rua da oficina |
| [Posto de Rony](registro/rony_shelter.webp) | Estacas atadas entre os passadiços do brejo |
| [Casa das Marés](registro/marsh_house.webp) | Madeira sobre o terreno úmido |
| [Sala de Lia](registro/lia_field_room.webp) | Seixos com musgo sob o cômodo e o anexo |
| [Observatório de Sora](registro/sora_observatory.webp) | Patamares de granito sob as duas salas |
| [Estufa](registro/flora_conservatory.webp) | Travertino claro abaixo do vidro |
| [Apiário](registro/verdelume_apiary.webp) | Vigas e postes de madeira envelhecida |

## O que pertence ao primeiro plano

A [pintura dos alicerces](alicerces.png) contém oito fiadas de pedra, tijolo e madeira. A [montagem](assentar.py) mede cada trecho livre da borda sul na silhueta pintada da planta. Projeta uma penumbra na direção oposta à da luz, incluindo o perfil dos próprios degraus. As peças da escada vêm da fachada correspondente, com uma rampa própria para a entrada de carga no depósito.

O [levantamento dos quintais](pintar.gd) rende a região na Godot em cada estação, sem moradores, construções ou árvores derrubáveis. O registro mantém o piso, a vegetação fixa e os detalhes dos terrenos. A posição externa da soleira é a origem da amostra. Reduzimos a saturação e o contraste em função da distância até o alicerce. A vista dos arredores é uma pintura sazonal, não acompanha mudanças do dia como a chegada de um visitante. O custo de pintar o quintal e a sombra recai sobre a preparação. No jogo, a sala consulta somente a vista da estação corrente, a prancha estrutural e sua própria pintura.

## Prova de enquadramento e memória

A [comparação de planos](medir.gd) alterna as duas versões no mesmo instante de uma partida da cena de distribuição. Confere a área de retorno real, a altura dos degraus, o arquivo correspondente à data e todos os pixels dos retângulos habitáveis. Passaram 1.388 verificações e 20.208.680 pixels internos em 124 vistas de [dia](registro/dia.json), e o mesmo número nas 124 vistas de [noite com movimento reduzido](registro/noite.json). O quintal e a prancha de alvenaria somam no máximo 1.851.908 bytes em RGBA na maior das plantas. O quintal é liberado na saída. A [prova de travessia](../../casario/soleiras/README.md) verifica o movimento pela mesma soleira.
