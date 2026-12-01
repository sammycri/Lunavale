# BL-020.01 — Origem, aceite, entrega e recompensa

Em 23/11/2026, a prévia E2 passou do título à volta da Aurora no Godot Compatibility do Windows, uma vez por teclado e outra por toque simulado em paisagem com margens seguras. O teste entrou na Casa do Recomeço, leu a lembrança no computador, conversou com Célia, deixou a oferta aberta, salvou e retomou, aceitou, colheu três nabos e voltou para contar a ela. A colheita atualizou o objetivo sem encerrar a missão. Célia ouviu o relato, o jogador conservou os nabos e viu o aviso com 40 ouros, também anotados em **Missões concluídas**. A entrada na Aurora exibiu o novo objetivo de retorno e o encerramento pagou uma única vez. [Teste de história](../../../tests/test_e2_opening_story.gd) · [Variante com toque](../../../tests/test_e2_touch_story.gd)

| Situação | Captura |
| --- | --- |
| Célia explica o pedido dos três nabos | [Oferta](01_oferta_de_celia.png) |
| O objetivo pede que você volte a Célia | [Colheita pronta](02_apos_tres_nabos.png) |
| O diário mostra os dois capítulos e seus pagamentos | [Histórico de missões](03_historico_das_missoes.png) |
| Célia oferece a entrega opcional de cinco nabos | [Pedido disponível](04_pedido_disponivel.png) |
| A entrega opcional recebe 100 ouros | [Pedido concluído](05_pedido_entregue.png) |
| O jogador entra na Aurora e entende o objetivo | [Gatilho de entrada](06_entrada_da_aurora.png) |

O teste do pedido opcional preparou cinco nabos no inventário e conduziu o restante pelos controles normais. Mesmo com os nabos, a primeira conversa mostrou a oferta. A recusa preservou materiais e oportunidade. O aceite persistiu pelo título e o diário indicou a destinatária. A entrega ocorreu na conversa com Célia e consumiu os cinco nabos uma vez. Estados anteriores foram mantidos pelos recibos e pelo índice do capítulo. Um capítulo de colheita salvo antes do aceite volta com a oferta e conserva o recibo do reencontro. [Teste de aceitação e entrega](../../../tests/test_e2_village_dialogue.gd)

As primeiras falas de Célia agora usam frases mais curtas e referências concretas à família, à horta e à praça. O áudio da conversa é ambiente e efeito de interface, sem voz gravada. A leitura inicial do relato apontou para a escrita e a cadência entre as falas. A percepção da personagem em jogo permanece parte do parecer humano da E2. [Falas e contexto](../../../scripts/vertical_slice_dialogue.gd) · [Implementação](../../../scripts/vertical_slice_main.gd)
