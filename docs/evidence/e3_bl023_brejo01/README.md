# Brejo Manso na prévia da E3

Quarto lote do BL-023, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, deixe o Bosque pelo leste. Pela passarela, a trilha norte chega à patrulha de Rony e a leste alcança a Casa das Marés. A bifurcação sul passa pelos juncos e termina no píer do Remanso. O mapa repete os destinos e indica a volta ao Bosque pelo oeste.

O píer tem seis por duas células. O mesmo retângulo define as tábuas e o apoio sobre a água. A margem usa o contorno existente para desenho da costa, movimento e arremesso. O desenho prolonga o remanso para além da área jogável. Juncos e folhas flutuantes distinguem a água do brejo da superfície de Lago Sereno. Placas e lanternas usam bases estreitas. As lanternas acendem a partir das 18h. [Composição e dimensões](../../../scripts/e3_marsh.gd)

| Captura | Verificação |
| --- | --- |
| [Entrada pelo Bosque](01_entrada.png) | Continuidade da passarela na transição. |
| [Patrulha](02_patrulha.png) | Sinalização para Rony junto ao cruzamento. |
| [Remanso](03_remanso.png) | Passagem da margem para as tábuas sobre a água. |
| [Fisgada](05_boia.png) | Boia em água aberta e recolhimento a partir do píer. |
| [Casa das Marés](06_casa_das_mares.png) | Soleira e acesso pela passarela. |
| [Mapa](07_mapa.png) | Posição na Casa das Marés e referência ao Bosque. |
| [Lanternas acesas e Lume](08_lanternas.png) | Travessia junto aos juncos ao anoitecer. |

O teste partiu de Nova história. Recebeu a vara de Iara, falou com Rony e pescou dois peixes no Remanso com uma entrada nova na fisgada. O progresso isolado recebeu seis madeiras para a primeira tentativa de adoção, com o guardião ainda pendente. A porta ficou fechada e os materiais permaneceram na mochila. Depois de registrar o guardião do quarto piso como derrotado no cenário de teste, o ensaio adotou Lume pela interação normal. A adoção consumiu seis madeiras e um peixe. O jogador atravessou a porta a pé, salvou e recarregou dentro da casa, depois voltou ao Remanso e ao Bosque. O relógio foi posicionado às 20h para a captura noturna. [Teste dos exteriores com `--marsh`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

O ensaio gráfico executou 5.798 quadros simulados e 3.849 eventos de entrada em um progresso isolado. A prova noturna da rede passou em 12 casos com e sem alvo. A revisão dos sete exteriores corrigiu a continuidade do terreno e das tábuas na chegada pelo oeste. [Passarela após a revisão](../e3_bl023_praca01/10_passarela_do_brejo.png)

O quinto lote do BL-024 abriu o abrigo de Rony junto à passarela oeste, com rotina de abrigo na chuva e prioridade para o encontro da Aurora. [Interior e rotina de Rony](../e3_bl024_rony01/README.md)

O sexto lote deu à Casa das Marés o armário de Ema, a cesta de Lume e uma rotina ligada à adoção. [Interior e rotina de Ema](../e3_bl024_ema01/README.md)
