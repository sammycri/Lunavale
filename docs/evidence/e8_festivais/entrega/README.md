# Um ano de festas em Lunavale

[Assistir ao curta de 2 min 10 s](filme/um-ano-de-festas.mp4) · [Diário de produção](../README.md) · [Cartões da E8](../../../21_backlog_producao.md#e8--festas-e-paisagem-de-lunavale)

![Cinco festas e a estante de lembranças na casa da fazenda](filme/lugares.webp)

## Duas maneiras de visitar

Na campanha normal, abra `.\tools\play.ps1` no Windows ou `godot --path . res://scenes/release.tscn` no Linux, a partir da pasta do projeto importado. No Linux, use a Godot 4.7.2. Ao obter uma cópia nova, rode `godot --headless --editor --path . --import` uma vez antes de jogar. O convite aparece na fazenda, e a agenda indica o lugar e o horário. O ano tem quatro estações de 14 dias. As cinco festas se somam às quatro tradições anteriores. A própria visita oferece conversas, uma brincadeira e uma banca. No dia seguinte, procure quem recebeu você. Na parede da casa da fazenda, a estante guarda o que você fez.

Para ir diretamente a uma data, use `.\tools\play.ps1 -FestivalTour todos` ou `bash tools/festival.sh todos`. Esse passeio abre uma escolha de festa e usa progresso separado. [Detalhes do lançamento](../../../../README.md). Os pacotes RC4 que já existiam são anteriores à E8. As instruções acima abrem o projeto atualizado.

| Quando | Onde | Qual é a graça de participar |
| --- | --- | --- |
| Primavera 4, 10h–16h | Correio de Volta, praça de Lunavale | Separar correspondência, carimbar um postal e decidir o destino da mensagem que ficou sem resposta na viagem de volta. |
| Primavera 13, 9h–15h | Varal das Estampas, Verdelume | Escolher e dispor folhas. A impressão sai espelhada no tecido que vai para o varal. |
| Verão 5, 13h–18h | Barquinhos do Remanso, Lago Sereno | Usar as rajadas e a corrente para passar entre as boias. O rastro na água mostra o percurso. |
| Outono 5, 15h–20h | Cantoria da Pedreira, Pedra Clara | Ouvir uma frase tocada nas pedras, responder e criar uma frase para os moradores. |
| Inverno 4, 16h–21h | Noite dos Caldos, Brejo Manso | Conhecer os pedidos dos vizinhos e servir cada tigela junto à fornalha. |

[Regras das brincadeiras](../design/brincadeiras.md) · [Moradores, bancas e lembranças](../design/README.md) · [A correspondência de Célia](../narrativa/correio/README.md) · [Filme com capítulos e legendas dos sons](filme/README.md)

## De onde vieram as decisões

Na [caça aos ovos e na feira de Stardew Valley](../stardew/README.md), a equipe saiu da fazenda, conversou com moradores, participou das atividades, comprou prêmios e voltou para casa. Na [Feira do Milênio de Chrono Trigger](../chrono/README.md), visitou os interlocutores e repetiu as sete atrações pelo menos três vezes. Há percursos reproduzíveis e registros das condições de cada ensaio. A [leitura de opiniões dos jogadores](../narrativa/README.md) inclui quem costuma pular uma festa e quem volta todos os anos. São relatos públicos selecionados, sem representatividade estatística.

Dessas observações saíram decisões concretas. Cada encontro começa pela chegada ao lugar. Conversar e olhar as bancas já faz parte do passeio. A pessoa escolhe quando começa a brincadeira. No Correio, a história da viagem reaparece numa escolha de correspondência. Na casa, o objeto e a conversa no dia seguinte dão continuidade à visita. A [síntese](../sintese.md) detalha como testar cada uma dessas decisões.

## Profundidade com câmera superior

O ponto de apoio no chão determina a ordem de desenho. A copa ou a cobertura ultrapassa a base física. Ao caminhar atrás de um volume alto, o personagem continua legível. A folha da porta gira em torno da dobradiça e revela o piso da sala. Vistos por dentro, degraus, fundação e quintal prolongam a mesma soleira. Sob a terra, o paredão tem espessura, e a escada se encaixa na face voltada para a câmera. A iluminação dos candeeiros alcança quem passa por eles, os reflexos na margem e o chão. Na Noite dos Caldos, a luz da instalação desaparece quando ela é desmontada.

| Cena para examinar | Registro |
| --- | --- |
| Pomar, mata, clareira e margens nas quatro estações | [Vegetação](../paisagem/vegetacao/README.md) e [terreno](../paisagem/terreno/README.md) |
| Personagem diante da porta, na soleira e dentro do cômodo | [Passagens em movimento](../paisagem/casario/soleiras/registro/passagens.mp4), [31 plantas mobiliadas](../paisagem/interiores/README.md) e [quintais](../paisagem/interiores/entorno/README.md) |
| Noite de inverno na passarela | [Comparação com as fontes acesas](../paisagem/luz/caldos.webp), [telhados](../paisagem/casario/inverno/README.md) e [pegadas](../paisagem/terreno/passadas/README.md) |
| Descida da superfície até uma arena | [Aurora](../paisagem/profundezas/minas/resultados/aurora.mp4), [Abismo](../paisagem/profundezas/minas/resultados/abismo.mp4) e [santuários](../paisagem/profundezas/README.md) |

As referências de Core Keeper e Children of Morta vieram das galerias das editoras. O [estudo de composição](../paisagem/README.md) distingue essas imagens das sessões jogadas de Stardew Valley e Chrono Trigger. O cenário e as obras das festas foram produzidos para os lugares, personagens e ofícios do próprio Lunavale.

## Provas da versão integrada

- [Dois anos de calendário](../longevidade/README.md) desde a tela de título até a manhã 112. Foram 18 visitas, 111 noites, 81.341 entradas e 1.813 verificações. O conteúdo dos 17.949 arquivos conferidos corresponde ao da aplicação normal.
- [Campanha](../paisagem/campanha/README.md) reunindo 28 provas. Seis percursos chegaram aos créditos. Três formas de entrada completaram os 24 pisos do Abismo após os créditos. Uma partida separada de vinte dias foi retomada do salvamento da manhã 20, com verificação dos arquivos anteriores.
- [Regressões](regressoes/README.md) com 65 execuções no Windows e dez no Linux. Os registros anteriores incluem os casos que falharam antes das correções e repetições.
- [Chrome e Android emulado](../paisagem/portatil/atual/README.md) com 171 verificações em cada ambiente, 40 imagens e 3.087 recursos conferidos. A [prova das interfaces das festas](../paisagem/portatil/festas/README.md) inclui duas larguras, controle e toque.
- [Desempenho](../paisagem/travessias/README.md) nas ruas e casas, [construção inicial das rotas](../paisagem/travessias/inicio/README.md) e [memória das ferramentas](../paisagem/portatil/ferramentas/README.md).

Os percursos usam entradas automatizadas, incluindo controle e toque simulados. Verificam as respostas do jogo e a continuidade dos arquivos. A descoberta espontânea de um lugar, as preferências de arte, o conforto do toque em aparelho físico e o ritmo percebido por uma pessoa permanecem questões de avaliação humana. As pendências de Mac, Android físico e iPhone e os aceites humanos da E7 conservam sua situação. Há pausas de primeira preparação e de travessia. Na praça do Chrome, o percentil 95 foi de 40,5 ms na prova portátil. A comparação das artes e as medições têm registros próprios para que seja possível conferir alcance e limites de cada resultado.
