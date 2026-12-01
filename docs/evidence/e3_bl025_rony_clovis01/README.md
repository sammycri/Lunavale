# Ofícios de Rony e Clóvis na E3

As atividades aparecem na prévia padrão aberta com `./tools/play.ps1 -E3Preview`. Cada clipe tem quatro poses, desenhadas a partir do morador original com o ImageGen integrado e registradas na escala do jogo. Os arquivos do catálogo de caminhada foram preservados. [Prompts](proveniencia.json) · [Arte de Rony](rony_fonte.png) · [Arte de Clóvis](clovis_fonte.png) · [Atlas em jogo](../../../assets/art/e3_resident_work/poses.png) · [Tempos](../../../assets/art/e3_resident_work/work.json)

## Rony anota a patrulha

Durante a chuva e no horário previsto, Rony volta do Brejo à mesa do abrigo. A posição fica à esquerda da mesa, fora da colisão. A pena passa sobre o registro, com os pés no chão. Abrir a conversa interrompe a anotação. O teste também passou pela recarga no abrigo, pela entrega dos ensopados e pelo acesso à Aurora depois da pista dada por Rony. A patrulha especial de rastros na chuva passou em separado. [Anotação no abrigo](registro_no_abrigo.gif) · [Captura completa](registro_no_abrigo.png) · [Teste gráfico](rony_grafico.txt) · [Teste sem janela](rony_sem_janela.txt)

## Clóvis examina uma engrenagem

Depois do reparo, Clóvis caminha até a estação de inspeção no horário de trabalho. Ele ergue a peça, gira junto ao visor e a baixa. O gesto só aparece após o despertar e se interrompe para conversar. O teste conferiu o reparo, a recarga na oficina e o primeiro diálogo de despertar. [Inspeção na oficina](inspecao_na_oficina.gif) · [Captura completa](inspecao_na_oficina.png) · [Teste gráfico](clovis_grafico.txt) · [Teste sem janela](clovis_sem_janela.txt)

## Revisão da marcha existente

O catálogo tem oito direções de repouso e caminhada para cada morador. Rony tem oito quadros únicos por direção. Clóvis tem oito nos perfis e seis nas demais vistas, com pivôs registrados para as folhas de tamanhos diferentes. O roteiro de Rony usou oeste, norte e sul nas duas travessias da soleira. O de Clóvis usou sul entre o despertar e a estação. Essas rotas conferem a seleção da arte nessas vistas. A prancha mostra que a alternância frontal de Rony ainda é pouco legível e que o contorno das pernas de Clóvis varia no perfil. As duas passadas seguem em revisão antes do aceite de locomoção do lote. [Rony no catálogo](rony_catalogo.png) · [Clóvis no catálogo](clovis_catalogo.png) · [Verificação das folhas](verificacao_das_folhas.txt) · [Retestes](regressoes.txt)


## Primeiras vistas revisadas

A prévia E3 usa a nova passada de Rony voltado para sul e as novas passadas de Clóvis nos dois perfis. Os pés palmados de Rony se alternam sob a túnica. As botas e placas de Clóvis conservam o volume visível ao cruzar, incluindo a perna mais distante. O atlas reaproveita os membros do repouso original de cada morador e conserva a escala e o pivô. [Rony no abrigo](marcha_revisada01/rony_sul.gif) · [Clóvis na oficina](marcha_revisada01/clovis_perfis.gif) · [Prancha de apoios e passagens](marcha_revisada01/apoios_e_passagens.png)

Cada vista tem 11 poses de partida, 28 de caminhada e três de parada derivadas da pose em que o morador parou. O Godot percorreu a partida, o ciclo e a parada pela navegação do abrigo e da oficina a 30, 60 e 144 Hz. A sola projetada oscilou até 2 px durante um mesmo apoio nas três frequências. Os testes repetiram as travessias, os gestos de trabalho e as recargas. Também passaram a patrulha de Rony na chuva e o percurso de Bento. [Auditoria do atlas](marcha_revisada01/auditoria_do_atlas.txt) · [Ensaio de Rony](marcha_revisada01/rony_grafico.txt) · [Ensaio de Clóvis](marcha_revisada01/clovis_grafico.txt) · [Frequências de Rony](marcha_revisada01/rony_frequencias.txt) · [Frequências de Clóvis](marcha_revisada01/clovis_frequencias.txt) · [Patrulha](marcha_revisada01/reteste_rainy-rony.txt) · [Bento](marcha_revisada01/reteste_bento.txt)

Neste primeiro lote, as outras 13 vistas e as curvas ainda estavam em revisão.
## Oito vistas e curvas

Rony e Clóvis agora usam partida, caminhada e parada nas oito direções na prévia E3. Cada vista mantém a arte de repouso original do morador como ponto de partida. A fase segue a distância percorrida e identifica o mesmo pé físico ao mudar de rumo. Quando o pé pode permanecer onde está, o controlador recompõe a perna a partir dos pixels do próprio sprite. A perna ganha um novo apoio se alcançar a posição exigiria esticar demais a passada ou esconder a sola. [Oito vistas de Rony](marcha_oito01/rony_oito_vistas.gif) · [Oito vistas de Clóvis](marcha_oito01/clovis_oito_vistas.gif) · [Curvas no abrigo](marcha_oito01/rony_curvas.png) · [Curvas na oficina](marcha_oito01/clovis_curvas.png)

Os 48 trechos retos cobrem os dois moradores nas oito vistas a 30, 60 e 144 Hz. Os seis circuitos percorrem 42 viradas. Nos apoios mantidos, a medição projetada variou até 1 px. Os dois moradores retomaram a mesma fase ao voltar a andar antes do fim de uma parada curta. Os ensaios de jogo cobriram também portas, trabalho, conversa e recarga. Célia e Bento passaram nos retestes do controlador compartilhado. [Auditoria das poses](marcha_oito01/auditoria.txt) · [Teste gráfico de Rony](marcha_oito01/rony_grafico.txt) · [Teste gráfico de Clóvis](marcha_oito01/clovis_grafico.txt) · [Retomada de Clóvis](marcha_oito01/clovis_retomada.txt) · [Reteste de Célia](marcha_oito01/celia.txt) · [Reteste de Bento](marcha_oito01/bento.txt) · [Patrulha na chuva](marcha_oito01/patrulha_chuva.txt)

Rony e Clóvis ganharam gestos no aviso da Aurora e na primeira conversa após o reparo. [Gestos em conversa](../e3_bl025_dialogos01/README.md) O lote seguinte usou a banca de Iara e o percurso entre o píer e o atendimento, com o empréstimo da vara. [Lote de Iara](../e3_bl025_iara01/README.md)

