# Encontros de Iara e expediente de Nilo

A [sessão de vida livre](../e7_comparativo_20_dias/lunavale/vida-livre/README.md) encontrou a mesma abertura de Iara na margem e na banca, um assunto parcialmente cortado e o catálogo comercial de Nilo na praça durante a pausa. A revisão foi jogada de novo a partir da mesma manhã arquivada do dia 11.

## Iara

- Na margem em dia seco, Iara transmite a pista das estacas e da corrente. Sob chuva, ela observa a espuma da janela e anota as mudanças no caderno. Sua pergunta opcional orienta a pescaria pelo trecho escuro junto ao píer.
- Na pausa junto às tábuas, Iara convida o jogador a ouvir a água. Ao anoitecer, comenta o reflexo que vê da margem. Em casa, fala do equipamento secando na banca. A primeira pista da campanha, os aniversários e os pedidos ativos continuam com suas falas e escolhas próprias.
- Em 960 × 540, a caixa cresce conforme as linhas de assuntos. Em 640 × 360, a despedida e a primeira resposta ficam fixas e o foco traz o assunto por inteiro para dentro da área rolável.

## Nilo

O código já oferecia o mesmo menu de compras a vários vendedores em conversa casual. As rotas de Nilo já tinham um turno de balcão, e a bíblia do jogo o identifica como dono da loja. A revisão associa compras e vendas à sua presença na loja e ao turno do balcão. Na praça, durante a pausa, **Consultar catálogo** mostra os mesmos lotes e preços e informa a volta às 12h50. Os outros vendedores conservam o atendimento definido em suas rotas. [Bíblia do mundo](../../01_biblia_do_mundo.md)

## Percurso de verificação

O [roteiro](rodada.gd) usa a carta, as soleiras, a vara, as falas e a cama pelos comandos normais. A aproximação usa a geometria do jogo. O relógio da cena e os avisos do HUD avançam juntos. O jogo grava cada descanso. O SHA-256 da origem do dia 11 foi conferido antes e depois da partida.

| Momento | Observação | Captura |
| --- | --- | --- |
| Dia 11, 7h54 | Em 960 × 540, a fala da margem, os quatro assuntos, a pergunta sobre as estacas e a despedida estão inteiros. | [Iara na margem](11-iara-na-margem.png) |
| Dia 11, 12h23 | Nilo na praça mostra preços e a hora da volta. Consultar e voltar à conversa preserva 501 ouros e 17 sementes. | [Catálogo na pausa](11-catalogo-na-pausa.png) |
| Dia 11, 13h20 | Na pausa, Iara fala da água por baixo das tábuas. Os assuntos e a despedida continuam visíveis. | [Pausa no píer](11-iara-na-pausa.png) |
| Dia 12, 7h51 | A mesma visita chega a Iara na banca sob chuva. O assunto de lembranças cabe em 960 × 540. Em 640 × 360, Tab desloca a leitura até o botão inteiro. A pergunta da água abre uma resposta voluntária e volta à conversa com o capítulo e as bandeiras intactos. | [Banca](12-iara-na-banca.png) · [Abertura compacta](12-iara-640.png) · [Assunto em foco](12-iara-640-assuntos.png) · [Resposta](12-iara-pista-de-pesca.png) |
| Dia 12, 12h31 | Nilo está no balcão. O mesmo lote abre a confirmação e a compra de quatro sementes por 48 ouros, de 501 para 453 ouros e de 17 para 21 sementes. | [Balcão](12-loja-no-balcao.png) · [Confirmação](12-confirmar-lote.png) · [Compra](12-compra-no-balcao.png) |
| Dia 13, 7h02 | O arquivo da manhã guarda 453 ouros, 21 sementes, cinco peixes e o capítulo 8. | [Manhã gravada](13-manha-gravada.png) · [Resumo do save](estado-final.json) |

A reprise gráfica em Xvfb completou 17.186 entradas, 49.641 quadros de simulação e 28 observações. Também passaram a reprise sem janela, as 32 verificações de compra e venda com teclado, controle e toque, a leitura longa e a escolha voluntária de Célia em duas resoluções, a primeira conversa de Iara na chuva, o pedido voluntário de jantar de Iara, a agenda da feira e o frete de Rui. [Recibo da reprise](rodada.json) · [Balcão](../../../tests/test_e7_nilo_trade.gd) · [Leitura e escolhas](../../../tests/test_e7_conversation.gd) · [Rotas dos moradores](../../../tests/test_e3_exteriors.gd)
