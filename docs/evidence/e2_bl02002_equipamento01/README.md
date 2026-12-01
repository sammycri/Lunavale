# BL-020.02 — Ferramentas conquistadas na abertura

A Nova história da prévia E2 abre com o baú e o computador como referências na Casa do Recomeço. A barra começa vazia, e os comandos só selecionam e usam equipamentos disponíveis. A mochila mostra as ferramentas adquiridas. Alimentos e provisões iniciais satisfazem as rotinas básicas enquanto o jogador conhece os moradores.

| Aquisição | Como acontece |
| --- | --- |
| Enxada | Abra o baú da Casa do Recomeço e retire a ferramenta. A próxima abertura leva ao armazenamento. |
| Regador e oito sementes de nabo | Aceite com Célia o pedido da primeira colheita. |
| Picareta e espada | Depois de contar a Célia como foi a colheita, converse com Bento e aceite o equipamento para a Aurora. |
| Vara | Pegue a reserva de Iara, no Lago Sereno. |
| Rede | Pegue a rede que Lia trouxe no Bosque dos Sussurros. |

O estado das ferramentas e as aquisições usam as flags e os recibos já salvos pelo jogo. O pedido dos nabos e os suprimentos de Célia entram na mesma transação. Se os materiais restantes somados aos nabos já colhidos não bastarem para cumprir o pedido, Célia oferece a quantidade que falta, uma vez naquele dia. O cálculo considera mochila, baús, plantas e recompensas pendentes. Um progresso sem a marca da nova abertura conserva o acesso às ferramentas anteriores. [Aplicação na prévia](../../../scripts/vertical_slice_main.gd) · [Estados de progresso](../../../scripts/vertical_slice_story.gd) · [Entrada e inventário](../../../scripts/main.gd)

Em 23/11/2026, o Godot Compatibility no Windows passou o percurso completo com teclado e outra vez com toque simulado e margens seguras. Os testes registraram tentativas de usar a barra vazia, aquisição no baú, regador e sementes ao aceitar, vara e rede, picareta e espada antes de progredir na história, ações reais nos canteiros e na mina e continuidade pelo título com as sete posições disponíveis. A variante de toque simulou a perda das sementes depois do aceite, pediu três de reposição, conferiu que Célia não ofereceu outro lote e concluiu a história pelo segundo piso. O ensaio de conversa carregou um progresso no formato anterior e conferiu as ferramentas, sementes e o recibo do pedido. [História](../../../tests/test_e2_opening_story.gd) · [Toque](../../../tests/test_e2_touch_story.gd) · [Continuação](../../../tests/test_e2_village_dialogue.gd)

[Começo da partida](01_inicio_sem_ferramentas.png) · [Enxada no baú](02_enxada_no_bau.png) · [Suprimentos de Célia](03_material_de_celia.png) · [Equipamento de Bento](04_equipamento_de_bento.png)
