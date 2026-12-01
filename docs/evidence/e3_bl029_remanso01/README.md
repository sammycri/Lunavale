# BL-029 — Vistoria do Remanso e acompanhamento dos pedidos

Depois de testar a maquete e prender o esboço à planta, o jogador pode falar com Davi e aceitar a vistoria. O pedido leva a dois pontos alcançáveis a pé. A primeira faixa azul fica na passarela a leste da oficina. A segunda fica na borda sul do píer do Remanso. Cada ponto pede uma confirmação para entrar no relatório.

O Diário mostra a origem, o pagamento, o número de anotações e os pontos que faltam. Com o relatório pronto, indica onde encontrar Davi. A entrega presencial paga 120 ouros e 24 XP de Natureza uma vez. O recibo também instala as réguas de cheia nas duas estacas. Elas permanecem visíveis após retornar ou recarregar.

[Oferta de Davi](07_oferta_davi.png) · [Faixa na passarela](08_estaca_com_faixa.png) · [Estaca no píer antes da vistoria](09_pier_do_remanso.png) · [Entrega pessoal](10_entrega_no_remanso.png) · [Régua instalada depois da entrega](11_regua_instalada.png)

O Diário também passou a acompanhar a **Observação da praça** e a **Carta do Bosque** depois do aceite. Registra as observações e mantém o desfecho no histórico. O caderno da escola recebe o desenho de Téo e a mesa do abrigo recebe as direções de Sol.

## Conferência dos doze pedidos de materiais

O [catálogo e a motivação de cada pedido](../../02_campanha_e_dialogos.md#missões-secundárias-por-vila) foram conferidos contra o código. Todos exibem ouro e XP antes do aceite e no recibo. Ter os itens deixa a oferta disponível. A entrega passa pelo morador presente e o recibo bloqueia outro desconto ou recompensa. A vistoria de Davi usa a mesma autoridade de recompensa, com progresso de campo em vez de consumo de materiais.

| Ensaio | Cobertura |
| --- | --- |
| [Vistoria gráfica](vistoria_grafica.txt) e [reteste sem janela](vistoria_sem_janela.txt) | Visita antes do aceite, oferta recusada e reaberta, dois pontos a pé, recarga em 1/2, relatório pronto, entrega, recompensa, réguas e conclusão após nova recarga |
| [Guarda dos doze pedidos](revisao_12_pedidos.txt) | Estoque anterior ao aceite, entrega recusada à distância e recibo já existente sem desconto de materiais, ouro ou XP |
| [Pedido de Célia na E2](pedido_e2.txt) e [corrimão de Otávio](entrega_corrimao.txt) | Entrega real, informação de ouro e XP, recibo, persistência e consequência na conversa |
| [Observação de Téo](diario_teo.txt) e [carta de Sol](diario_sol.txt) | Aceite, pontos no mundo, retorno para concluir e permanência no Diário |
| [Transporte de Rui](transporte_rui.txt) | Frete entre Pedra Clara e Lunavale com entrega física ao balcão e pagamento persistente |
| [Lia](pedido_lia.txt) e [Caio](pedido_caio.txt) | Entrega presencial de insetos, persistência e coleção de capturas |
| [História da E2](historia_e2.txt) | Progressão até a volta pela escadaria da Aurora |
| [Oficina](regressao_oficina.txt), [Brejo](regressao_brejo.txt), [rotina de Davi](rotina_de_davi.txt) e [auditoria de mundo](auditoria_mundo.txt) | Maquete, soleira, adoção, colisão da margem, movimento fora da região, 29 interiores e 5.712 destinos |

Os ensaios de mundo usam `tests/test_e3_exteriors.gd` com `--e3-preview` e seleções `--davi-survey`, `--request-guards`, `--school`, `--sol`, `--rui` e `--boarding --card-table --card-dialogue`. O ensaio de Célia usa `tests/test_e2_village_dialogue.gd`. Os testes de campo preparam a hora de encontro para isolar a agenda e andam pelos caminhos do jogo. A conferência negativa dos doze pedidos prepara o estoque e invoca o mesmo callback de entrega para verificar a condição de presença.

Este primeiro lote confirma pedidos de materiais, transporte e atividades de campo. O [lote de encerramento](../e3_bl029_praca01/README.md) acrescenta a horta, o reparo do poço e o teste da entrega de peixes.
