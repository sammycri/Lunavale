# A volta a Lunavale

O telefone marca três momentos da vida do protagonista. Na infância, o pai tira o cabo da linha para conectar o computador. Ao partir para a cidade, o filho promete ligar aos domingos. Mais tarde, é no telefone que chega o convite de dona Célia para voltar. São 26 planos em 3min26s, desde o primeiro jogo ao lado do pai até a chave na porteira. [Filme completo com som](volta-a-lunavale.mp4) · [História oficial](../../../luna_vale_historia.md) · [Roteiro da campanha](../../02_campanha_e_dialogos.md)

## A pintura do vale

A pintura que Sammy escolheu é a referência de posição e cor. O fundo contém as partes que precisam reaparecer quando o vento afasta uma folha ou quando uma nuvem passa. Sobre esse fundo, um atlas guarda **16 recortes registrados nas coordenadas da pintura**. Em repouso, o conjunto recompõe os pixels da imagem original. [Imagem de referência](../../../assets/art/opening/valley_title.png) · [Fundo reconstruído](../../../assets/art/opening/title_layers/vale-fundo.png) · [Recortes](../../../assets/art/opening/title_layers/vale-planos.png) · [Registro e reprodução](../../../tools/art/separate_title_landscape.py)

| O que se vê | O que se move |
| --- | --- |
| Céu e serra | Três bancos de nuvens se deslocam em velocidades diferentes. O sol e a linha do horizonte dão uma referência imóvel. |
| Lago e rio | A superfície da água e as faixas claras do reflexo têm deslocamentos próprios. As casas das margens permanecem firmes. |
| Chaminés | A base de cada coluna de fumaça fica presa à boca da chaminé. A parte alta se inclina e se desfaz em ondulações. |
| Ipê, pomar e caminho | O vento atravessa a copa, os arbustos e cinco grupos de capim e flores. Pétalas e andorinhas cruzam a paisagem. |

No ensaio gráfico do título, uma amostra de 2,8 segundos registrou mudanças nos pixels das nuvens, ipê, fumaça, reflexos e capim. Sol, porta e marca permaneceram estáveis. Em movimento reduzido, os quadros separados por 8,9 segundos foram idênticos. As 537 verificações de foco, fontes, margens e controles passaram em 480 × 270, 640 × 360, 960 × 540 e 1280 × 540. [Composição na Godot](../../../scripts/title_landscape.gd) · [Ensaio temporal](animar_titulo.gd) · [Ensaio do menu](../../../tests/test_e7_title_layout.gd)

## Montagem de 1º de dezembro de 2026

| Tempo | O que acontece |
| --- | --- |
| 0:00–0:30 | O pai herda um computador de um tio. Faltam cabos, sobra curiosidade. A tela finalmente acende. No jogo que alguém deixou instalado, o pai erra o salto e o filho pede a vez. |
| 0:30–1:00 | O chamado dos amigos e os passos da amarelinha chegam do quintal. O menino fica para mais uma partida. Depois quer entender quem ensinou o boneco a pular. Na praça, o menino conta a um viajante sobre o computador de casa. O homem pega um lápis e desenha a ligação do telefone ao computador no verso de um envelope. A ponta do lápis e o som do grafite acompanham o traço entre os dois aparelhos. |
| 1:00–1:18 | Em casa, o pai segue o desenho, tira o cabo do telefone e encaixa o conector no modem. Ouvimos cinco segundos da resposta do outro modem. Em outra noite, o menino vê no monitor a casinha que desenhou no caderno. |
| 1:18–1:42 | Pela janela do ônibus ele se despede dos pais. Estuda de dia e trabalha nos próprios projetos à noite. Quando os perde, ainda sente vontade de telefonar para contar as coisas boas. |
| 1:42–2:05 | Já adulto, apresenta a inteligência artificial que criou e ensinou a melhorar sozinha. A sala se enche, e o telefone não para de tocar. |
| 2:05–2:37 | Um cliente agradece pelo programa que agora fará o trabalho. Depois, uma manhã inteira se passa diante da mesma tela, sem que ele aperte uma tecla. Sem o último contrato, vende o que pode. |
| 2:37–2:52 | Entre as caixas, chega a mensagem da vizinha que foi quase uma segunda mãe. “A chave continua no mesmo lugar. Não precisa explicar nada, só volta pra casa”. |
| 2:52–3:26 | No ônibus de volta, ele escreve que está bem e não envia. A ponte traz lembranças pelo som da tábua sob seu pé. Na porteira ainda diz que é só de passagem. Ao encontrar a chave, só quer entrar. |

As seis pinturas desta revisão mostram o quintal, a praça do viajante, o modem, a primeira criação, a noite de estudos e a fotografia da família. As mãos, o fio, a superfície da fonte, os colegas no quintal e os demais elementos têm movimento local. A vista pela janela na volta conserva o vale em camadas do título. A opção de movimento reduzido permite ler a mesma história com as pinturas em repouso. Música e efeitos acompanham o relógio do filme ao pausar ou avançar. [Pinturas](pinturas.md) · [Falas e durações](../../../scripts/intro_film.gd) · [Partitura e efeitos](../../../tools/art/score_opening.py) · [Compositor das camadas](../../../scripts/intro_film_layers.gd) · [Preparação das pinturas](../../../tools/build_intro_film_layers.py)

## Som da conexão discada

Para a ligação da casa, usamos a gravação *Dial up modem noises*, de William Termini. Ela registra um modem conectando-se a um provedor por uma linha telefônica. O titular disponibilizou a gravação em domínio público. A referência de Sammy, `dial-up-sound_1.mp3`, reproduz a mesma sequência; a comparação dos espectros confirmou o alinhamento em oito trechos entre 2 e 25 s. A montagem usa os primeiros cinco segundos da conexão editada, de 9,975 s a 14,975 s na fonte de 44,1 kHz. A velocidade e o nível da gravação são os da edição anterior. O som entra 1,32 s depois do início do plano, com o plugue já encaixado. Os dígitos, o tom de linha e a chamada ficaram antes do corte. Há uma amostra isolada dos efeitos do jogo para ouvir esse trecho. [Ouvir a conexão do modem](capturas/conexao-do-modem.mp3) O arquivo original acompanha as ferramentas de produção para permitir remontar a cena. SHA-256 `52cb128a6e07cba77c7a571238bb16356a9a84e4d50c9e37a714c1f54da7cc21`. [Original e licença no Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Dial_up_modem_noises.ogg) · [Gravação-fonte no projeto](../../../tools/art/dial_up_modem_noises.ogg)

## Como assistir no jogo

Quando já existe uma campanha salva, **Rever prólogo** aparece no menu inicial, reproduz o filme e volta ao título. **Nova história** exibe o filme antes da tela de controles e da chegada à fazenda. Ao iniciar sobre uma campanha existente, o jogo pede confirmação. Durante o filme, é possível pausar, avançar um plano ou confirmar que se deseja pular. **Continuar** abre a partida salva. [Teste da abertura](../../../tests/test_e7_opening.gd) · [Percurso da fazenda ao computador](../../../tests/test_e2_opening_story.gd) · [Capturas](capturas/) · [Animação do título](capturas/titulo-animado.webp)

## Validação no jogo

A reprise natural com a conexão discada percorreu os 26 planos na Godot 4.7.2 e voltou ao título em 206,09 s. As 16 verificações cobriram a ordem e a presença das legendas, os controles de reprodução, o retorno ao título e o hash do save da campanha. A rodada de legibilidade conferiu quatro tamanhos de janela, duas escalas de texto e os dois trechos de cada um dos 26 planos (416 combinações). O ensaio de toque em janela compacta percorreu a fazenda até o computador e recarregou a lembrança. A galeria final reuniu 260 amostras dos planos, 120 das seis pinturas com câmera fixa e 36 do apoio dos pés na ponte. Os arquivos de arte e as camadas usadas pela Godot foram conferidos após a importação. [Visão dos 26 planos](capturas/montagem-26-planos.webp) · [Encontro na praça](capturas/18-viajante.png) · [Seis gestos em detalhe](capturas/seis-gestos-em-detalhe.webp)

Na praça, a nova pose deixa o cotovelo, o antebraço e os dedos da mão apoiada visíveis sobre a calça. A outra mão se move enquanto o menino fala. Nove amostras da animação e uma em movimento reduzido confirmaram que o braço apoiado permanece no mesmo lugar. Na viagem de volta, a moldura do ônibus fica fixa e a câmera acompanha o rio em direção às casas. Quatro amostras da viagem em movimento reduzido reproduziram o mesmo enquadramento.

Na amarelinha, o teste de câmera fixa revelou restos de sapato no jardim e um recorte na saia no ponto mais alto do salto. A revisão refez o trecho revelado do jardim e a silhueta móvel. No conector do modem, a revisão limpou a chapa atrás da mão e ajustou a borda do fio. A recomposição em repouso conservou os pixels das pinturas originais.

## Reprodução técnica

O ensaio do encaixe conferiu 2.716 amostras do cabo em quinze momentos, da aproximação da mão à permanência no soquete. O quadro em repouso reproduziu a pintura de origem. [Encaixe e continuidade do cabo](capturas/modem-cabo-unico.webp)

A cena de gravação usa as mesmas pinturas, legendas, movimentos e tempos do prólogo jogável. O MP4 definitivo tem 4.945 quadros em 960 × 540, a 24 fps, duração de 206,042 s e áudio AAC estéreo. A conexão ocupa 1:01,320–1:06,320. Cinco janelas do MP4 foram comparadas com a edição anterior, uma por segundo. Em todas, a defasagem ficou abaixo de 3 ms. A trilha musical fica em silêncio durante todo o trecho. O arquivo tem 96.888.054 bytes e SHA-256 `f8ad4909c7c2f6b135da962fda8b165f82a15849b0f89a6a8b3302a0a02a334f`. [Cena de gravação](filmar.gd) · [Filme](volta-a-lunavale.mp4) · [Tema musical](../../../assets/audio/opening/tema_do_regresso.ogg)
