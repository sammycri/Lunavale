# A volta a Lunavale

No título, a casa e o vale acordam ao amanhecer. No prólogo, o jogador descobre por que foi tão difícil para o protagonista voltar a essa casa. A montagem dura dois minutos. Começa com o pai ligando o computador herdado e termina quando o filho encontra a chave. A descoberta do que há na casa fica para a primeira caminhada do jogador. [Filme completo com som](volta-a-lunavale.mp4) · [Nove segundos da tela inicial](capturas/titulo-animado.webp) · [História oficial](../../../luna_vale_historia.md) · [Roteiro da campanha](../../02_campanha_e_dialogos.md)

## A pintura do vale

A pintura que Sammy escolheu é a referência de posição e cor. O fundo contém as partes que precisam reaparecer quando o vento afasta uma folha ou quando uma nuvem passa. Sobre esse fundo, um atlas guarda **16 recortes registrados nas coordenadas da pintura**. Em repouso, o conjunto recompõe os pixels da imagem original. [Imagem de referência](../../../assets/art/opening/valley_title.png) · [Fundo reconstruído](../../../assets/art/opening/title_layers/vale-fundo.png) · [Recortes](../../../assets/art/opening/title_layers/vale-planos.png) · [Registro e reprodução](../../../tools/art/separate_title_landscape.py)

| O que se vê | O que se move |
| --- | --- |
| Céu e serra | Três bancos de nuvens se deslocam em velocidades diferentes. O sol e a linha do horizonte dão uma referência imóvel. |
| Lago e rio | A superfície da água e as faixas claras do reflexo têm deslocamentos próprios. As casas das margens permanecem firmes. |
| Chaminés | A base de cada coluna de fumaça fica presa à boca da chaminé. A parte alta se inclina e se desfaz em ondulações. |
| Ipê, pomar e caminho | O vento atravessa a copa, os arbustos e cinco grupos de capim e flores. Pétalas e andorinhas cruzam a paisagem. |

No ensaio gráfico do título, uma amostra de 2,8 segundos registrou mudanças nos pixels das nuvens, ipê, fumaça, reflexos e capim. Sol, porta e marca permaneceram estáveis. Em movimento reduzido, os quadros separados por 8,9 segundos foram idênticos. As 537 verificações de foco, fontes, margens e controles passaram em 480 × 270, 640 × 360, 960 × 540 e 1280 × 540. [Composição na Godot](../../../scripts/title_landscape.gd) · [Ensaio temporal](animar_titulo.gd) · [Ensaio do menu](../../../tests/test_e7_title_layout.gd)

## Montagem

| Tempo | Ação e som |
| --- | --- |
| 0:00–0:24 | O pai e o menino ligam o CRT. No primeiro jogo que o filho programou, a tecla de espaço põe um boneco em movimento. O pequeno salto ganha dois planos para que se vejam o erro e a segunda tentativa. |
| 0:24–0:53 | Pela janela do ônibus, o filho vê o pai acenar. Promete telefonar aos domingos. Anos depois, a ligação de casa toca enquanto ele apresenta sua IA e posa para uma foto. |
| 0:53–1:18 | Um cliente o dispensa. A máquina continua trabalhando; a cadeira dele fica vazia. O último gesto no escritório é virar o crachá para baixo. |
| 1:18–1:35 | No apartamento entre caixas, chega a mensagem de Célia. Na viagem, ele tenta responder, apaga o que escreveu e reconhece os morros pela janela. |
| 1:35–2:00 | Os pés encontram a velha tábua da ponte. Na porteira, ele ainda insiste que está só de passagem. Diante da porta, procura a chave. |

O aceno, a tecla de espaço, a ligação que ele evita e o crachá são escolhas de encenação para o arco descrito no guia. A mensagem de Célia vem do diálogo da campanha. Quatro pinturas foram criadas com o ImageGen integrado para esses momentos. As legendas dão alguns instantes para o jogador ler a imagem antes de entrar. A música e os efeitos acompanham o mesmo relógio, inclusive depois de pausar ou avançar. [Pinturas, referências e instruções de arte](pinturas.md) · [Montagem, falas e durações](../../../scripts/intro_film.gd) · [Partitura e efeitos](../../../tools/art/score_opening.py)

Nove pinturas com dimensões de 768 × 432 têm fundos reconstruídos e 21 recortes, entre eles a mão sobre o teclado, o personagem dentro do CRT, o público no palco, o telefone, as duas pernas do viajante e o corrimão que passa à frente dele. A partir do primeiro passo, o compositor revela uma faixa contínua de encosta e corrimão reconstruídos no lugar de origem do corpo. A camada de registro devolve a aparência exata da pintura no modo de movimento reduzido. A vista pela janela na volta usa a mesma paisagem em camadas do título. A preferência de movimento reduzido mantém as pinturas estáveis e deixa a história avançar na mesma ordem. [Camadas do filme](../../../assets/art/opening/film_layers/) · [Compositor](../../../scripts/intro_film_layers.gd) · [Reconstrução e prova de registro das pinturas](../../../tools/build_intro_film_layers.py)

## No jogo

**Nova história** abre o filme; uma campanha existente pede confirmação antes de ser substituída. **Continuar** abre a partida salva. **Rever prólogo** exibe a abertura e devolve o jogador ao título. O filme oferece pausa, avanço e confirmação para pular. Em uma nova partida, a última cena leva à tela de controles e à fazenda. [Teste da distribuição](../../../tests/test_e7_opening.gd) · [Percurso da fazenda ao computador](../../../tests/test_e2_opening_story.gd) · [Capturas do jogo](capturas/) · [Montagem dos quinze planos](capturas/montagem-15-planos.webp) · [Estudo do apoio dos pés na ponte](capturas/ponte-contatos.webp) · [Corrimão e encosta atrás da figura](capturas/ponte-fundo-reconstruido.webp)

## Validação da nova montagem

Na cena de distribuição da Godot 4.7.2, as 16 verificações passaram. A reprodução acompanhou os 15 planos em ordem e voltou ao título em 120,38 s. Pausa, retomada, avanço, salto cancelado e salto confirmado passaram pelos controles normais. A posição do jogador e o relógio da fazenda ficaram parados durante o filme. O arquivo de progresso manteve o mesmo SHA-256 após a reprise. Outro percurso testou a chegada ao computador e a recuperação da lembrança ao recarregar, inclusive por toque simulado em janela compacta. A revisão de legendas cobriu quatro dimensões e as escalas de 100% e 155% em 240 verificações. Em telas pequenas com fonte ampliada, a frase se divide em duas partes.

A gravação do filme tem 2.881 quadros a 24 fps em 960 × 540, H.264 com som AAC estéreo. O último quadro encerra o arquivo em 120,04 s. As amostras de som foram confrontadas com a música e os efeitos da montagem. O MP4 usa a composição de apresentação, com legendas em tela cheia. No jogo, os comandos de reprodução ficam abaixo da imagem. [Ver a gravação](volta-a-lunavale.mp4) · [Cena de gravação](filmar.gd) · [Ouvir o tema](../../../assets/audio/opening/tema_do_regresso.ogg)
