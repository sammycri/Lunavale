# Fechamento do BL-025 — Rui, Sol e Baltazar

Rui confere a etiqueta da caixa de Nilo e abre o livro de fretes pela conversa. A caixa só fica em trânsito após o aceite no estrado ou na conversa sobre a encomenda. O balcão de recebimento paga 85 ouros uma vez, mesmo durante a pausa de Nilo na praça.

Sol marca a trilha numa folha de campo. A conversa abre a carta e deixa o jogador escolher se leva a folha. Os dois marcos conferidos em campo continuam necessários para atualizar a legenda.

Baltazar confere os envelopes. A conversa dá acesso ao livro e acompanha o aceite, o depósito da carta de Gaspar e a baixa do carimbo. O fechamento também mostrou o cumprimento de Bento, que apresenta uma ferradura no retrato antes de voltar à bigorna.

## Capturas

| Morador | Movimento | Trabalho | Conversa |
| --- | --- | --- | --- |
| Rui | [Oito direções](rui_oito_vistas.png) | [Etiqueta](rui_etiqueta.gif) | [Faixa azul](rui_conversa.gif) |
| Sol | [Oito direções](sol_oito_vistas.png) | [Carta do Bosque](sol_carta.gif) | [Folha de campo](sol_conversa.gif) |
| Baltazar | [Oito direções](baltazar_oito_vistas.png) | [Envelopes](baltazar_envelopes.gif) | [Lacre](baltazar_conversa.gif) |

[Caixa em trânsito](rui_03_carga_em_transito.png) · [Frete entregue](rui_05_entrega.png) · [Marco da figueira](sol_03_marco.png) · [Legenda revisada](sol_04_legenda.png) · [Carimbo do lago](baltazar_04_carimbo.png) · [Baixa da carta](baltazar_05_baixa.png) · [Cumprimento de Bento](bento_cumprimento.gif)

Os recortes vêm da prévia em Godot Compatibility a 960 × 540, ampliados por vizinho mais próximo. Os GIFs seguem a cadência de cada clipe, com pausa no quadro final da conversa.

## Verificação

| Ensaio | O que passou |
| --- | --- |
| [Depósito de Rui](deposito_grafico.txt) | Etiqueta, aceite voluntário, recarga em trânsito, pagamento único e retorno na chuva |
| [Abrigo de Sol](abrigo_grafico.txt) | Mapa, folha de campo, marcas, revisão da legenda, recarga e retorno na chuva |
| [Correio](correio_grafico.txt) | Envelopes, rota da carta, depósito, baixa, recarga e volta ao balcão na chuva |
| [Bento](bento_grafico.txt) e [Célia](celia.txt) | Cumprimento, bigorna e reteste de chá e locomoção |
| [Quarto de Sol](quarto_sol.txt), [quarto do correio](quarto_correio.txt) e [pensão](pensao.txt) | Descanso, deslocamento pelo interior e recarga |

A marcha dos três moradores passou por 72 trechos retos e 63 curvas a 30, 60 e 144 Hz. A projeção de um apoio mantido variou até 1,41 px nas curvas. Em alguns quadros, a bota livre ou a roupa encobre a sola. A auditoria da transparência conferiu esses casos e os pixels ligados à silhueta. [Auditoria dos recortes](recortes.txt)

A conferência do elenco registra 24 residentes, 192 vistas, manifesto de movimento, clipe de ocupação, gesto de interação e percurso verificado de cada morador. Célia tem cumprimento no mundo. As conversas de aviso de Rony e despertar de Clóvis têm retratos próprios. [Cobertura completa](cobertura_24.json) · [Rony e Clóvis em conversa](../e3_bl025_dialogos01/README.md)

Para rever no Godot, execute `./tools/play.ps1 -E3Preview`. O mesmo jogo roda em `tests/test_e3_exteriors.gd` com `-- --e3-preview --rui`, `--sol`, `--post` ou `--bento-e3-release` e um progresso temporário.

[Fontes, prompts e hashes](../../../assets/art/e3_rui_sol_baltazar/provenance.json) · [Composição de marcha e ofícios](../../../tools/compose_rui_sol_baltazar_preview.py) · [Composição dos retratos](../../../tools/compose_resident_dialogues.py)

