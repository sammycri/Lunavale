# BL-029 — Produção, reparo e pedidos na praça

## Canteiro de lembranças

O quadro da praça oferece o pedido de Célia. A entrega presencial de cinco nabos rende 100 ouros e 25 XP de Cultivo e abre a horta comunitária a leste do poço. O resultado aparece no recibo e na conversa de Célia, e a inspeção da horta acompanha o crescimento. O jogador pode caminhar entre os dois canteiros. O dia da entrega fica salvo. Um progresso anterior com a entrega registrada e sem data adota a horta madura.

[Canteiros vazios](20_canteiros_vazios.png) · [Brotos após a entrega](21_primeiros_brotos.png) · [Brotos depois de Continuar](22_brotos_apos_recarga.png) · [Horta madura](24_horta_madura.png)

O [ensaio gráfico](horta_grafica.txt) inicia pela tela de título, consegue os insumos no prólogo, planta, rega e colhe os cinco nabos. Em seguida, entrega a colheita, salva com os brotos no lugar e acompanha a horta por dois dias.

## Balde de volta ao poço

Depois de entregar seis cobres no pedido **Cobre honesto**, o jogador pode aceitar de Bento uma abraçadeira para o balde da praça. Levar a peça ao poço e prendê-la na alça rende 80 ouros e 18 XP de Mineração. A inspeção e o Diário mostram o resultado, e a alça recebe a peça de cobre. O pedido de cobre e o reparo têm recibos próprios.

[Alça partida](01_balde_com_alca_partida.png) · [Oferta de Bento](02_oferta_de_bento.png) · [Reparo concluído](03_balde_consertado.png)

O [ensaio gráfico](reparo_grafico.txt) parte com cobre preparado no progresso de teste. Confere a oferta após a entrega presencial a Bento, recarrega com a abraçadeira em mãos e outra vez depois de concluir o reparo, com uma única recompensa.

## Jantar depois da espera

O [ensaio de Iara](jantar_de_iara.txt) empresta a vara, visita a oferta no horário do píer e realiza duas pescarias com a fisgada no tempo da boia. A entrega de três peixes deixa um na mochila, paga 140 ouros e 25 XP de Pesca e revela que os peixes vão para Dora. O recibo, o peixe restante e os valores persistem após recarregar.

## Cobertura

A [auditoria dos doze pedidos](guardas_dos_doze.txt) confere aceite voluntário, presença na entrega e proteção do recibo. Os [percursos de entrega](../../../tests/test_e3_exteriors.gd) também verificam as devolutivas individuais. A [Vistoria do Remanso](../e3_bl029_remanso01/README.md) documenta observação, exploração, transporte e as atividades de campo de Davi, Sol e Téo.

| Ensaio | Cobertura |
| --- | --- |
| [Praça](regressao_da_praca.txt) e [escola](regressao_da_escola.txt) | Travessias da praça e atividade de observação de Téo após a colocação da horta e do balde |
| [Interiores](auditoria_dos_interiores.txt) e [rotinas](rotinas_dos_moradores.txt) | Acessos, destinos dos moradores e deslocamentos com gravação e recarga |
| [História](abertura_da_historia.txt) | Abertura da fatia E2 e retorno à superfície |

| Pedido | Evidência de entrega presencial |
| --- | --- |
| s01 · Célia | [Horta](horta_grafica.txt) |
| s02 · Bento | [Cobre entregue antes do reparo](reparo_grafico.txt) |
| s03 · Lia | [Asas no caderno](../e3_bl029_remanso01/pedido_lia.txt) |
| s04 · Otávio | [Corrimão](../e3_bl029_remanso01/entrega_corrimao.txt) |
| s05 · Mara | [Mostruário](../e3_bl024_mara01/README.md) |
| s06 · Iara | [Jantar](jantar_de_iara.txt) |
| s07 · Nara | [Amarra reforçada](../e3_bl025_nara01/README.md) |
| s08 · Ema | [Casa das Marés](../e3_bl025_davi_ema01/README.md) |
| s09 · Rony | [Patrulha](../e3_bl024_rony01/README.md) |
| s10 · Joana | [Posto comunitário](../e3_bl024_joana01/README.md) |
| s11 · Flora | [Mudas](../e3_bl025_flora01/README.md) |
| s12 · Caio | [Aula sobre vaga-lumes](../e3_bl029_remanso01/pedido_caio.txt) |

Os ensaios novos do lote usam `tests/test_e3_community_garden.gd` com `--e3-preview` e `tests/test_e3_exteriors.gd` com `--e3-preview` e uma seleção entre `--well-repair`, `--iara-dinner` e `--request-guards`, sempre em progresso isolado.
