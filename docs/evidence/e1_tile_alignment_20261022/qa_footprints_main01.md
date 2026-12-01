# QA independente — reservas retangulares Main 01

Aceito o resultado **somente lógico** de `test_tile_resource_footprints_main.gd`: 586 verificações, duas entidades (2×1/starter e 1×2/iron), seis gestos, 252 InputEvents e zero falhas. As 17 fontes antes/depois/atuais conferem com o recibo.

A leitura do teste e dos resultados confirma duas células por entidade compartilhando ID e HP, força independente da área, remoção e recompensa únicas, vizinho do mesmo tipo preservado, terceiro gesto vazio sem custo/loot e travessia real das duas células após a remoção. O relógio normal é confrontado com literais escolhidos pelo ponteiro; o ledger energético inclui regeneração por update. Durante os gestos e aproximações não há deslocamento para ajustar contato.

**Ponto ainda aberto:** os impactos nas duas células de cada entidade usam a mesma âncora legada de apresentação. O PASS não resolve feedback por célula ou golpe visual sobre recursos grandes. A fixture usa geometria legada em memória, explicitamente, sem registrar arte. Não há PNG, arte, gerador, publicação, save ou migração aprovados aqui; a reconstrução atual do gerador permanece 1×1. AStarGrid da mina não foi validado. O teste não cobre 2×2, outras direções/tiers/taxas ou todos os arranjos de mundo.

O recibo resume 457 updates, mas não preserva cada estado: li a recorrência e os asserts, sem alegar auditoria independente de um timeline inexistente. Sem Godot ou edições de fontes por este revisor. O JSON irmão registra hashes e limites completos.
