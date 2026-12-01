# QA de leitura — contrato normal nos testes de regressão

21/10/2026. Escopo específico: `tests/normal_mining_test_contract.gd`, SHA256 `fe4f1b22e55b2e12b332765ccd624208218718e9d4ccfae00922da0f86d78aff`, e o trecho de mineração de `tests/test_visual_space_flow.gd`. Não executei motor e não alego revisão integral dos nove testes atualizados pela integração.

O novo oráculo consulta somente o booleano público `pointer.enabled` e usa constantes literais: família normal habilitada = 475 ms e contato 190 ms quando o heading tem y positivo (S/SE/SO), 140 ms nas demais vistas; fallback = 420/210 ms. Não usa seletor de chave, duração ou contato produtivos para calcular o esperado. Em `capture_matches`, os valores produtivos são o observado que se compara a esse esperado. Uma publicação habilitada inválida não é convertida em fallback por um teste de `valid`: a ausência da captura da família faz a asserção falhar.

No trecho visual-space, a entrada real primeiro precisa preservar HP, recompensa e energia. Em seguida o teste avança até o último tick inteiro estritamente antes do contato independente (`contact_seconds−1µs`) e exige HP intacto. Mais dois ticks atravessam o evento; então exige dano, custo único e recompensa somente na quebra. O restante até 500 ms verifica que não há repetição e que o gesto terminou. Assim, 183 ms não é indevidamente chamado de antecipação de um golpe lateral de 140 ms.

Não vejo nesse trecho uma alteração que esconda contato antecipado. A execução da suíte completa e o exame de eventuais falhas continuam com a coordenação; este parecer de leitura não aprova arte, campanhas ou publicação.
