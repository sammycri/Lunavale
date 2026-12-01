# Sessão31 — re-QA de fonte02 após recusa pré-Main

23/10/2026. **Favorável a parse e smokes novos sob fonte02 `17b95810c49b668aeff004db229e1a687250668af11085fe78b16c96915d3f77`.** A fonte01 e seu gate permanecem históricos; a tentativa positiva01 está retida. Este parecer ainda não aceita a execução positiva da sessão31.

Li o diff completo fonte01→02. A mudança acrescenta apenas `_matches_stop_source` e substitui o guard da lista/índice; todas as 31 definições e as demais funções continuam iguais à01. As 30 candidatas/clips anteriores e os cinco PNGs da nova entrada mantêm os hashes. Gate focal `75cc0c58…` e candidata `243e5a5e…` permanecem idênticos; não houve mudança de arte ou cobertura para resolver a recusa.

A auditoria independente executou **138 verificações, sem falhas**. A lista precisa ser Array e conter exatamente um item antes do acesso ao índice0. O helper admite apenas TYPE_INT/TYPE_FLOAT, exige valor finito, integral e exatamente igual ao índice esperado3. A mesma validação cobre `source_frame` do gate e da candidata. Assim, o número JSON3.0 pode ser aceito sem truncar3.9, converter string ou aceitar booleano. Empty/múltiplos/não-array/outro índice/string/nulo/NaN/infinito continuam fora do contrato. Os16 casos CPU documentam essa leitura; **não são execução GDScript**.

A causa original está confirmada por prova de motor feita pela coordenação: `array_type_probe01.gd` na Godot4.7.2 registrou elemento JSONfloat(type3), literalint(type2), array_equal=false e scalar_equal=true. Conferi script e console e pincei seus bytes na auditoria. Essa prova explica a recusa01; não substitui o smoke positivo da nova fonte. A revisão estática01 não detectou essa semântica de igualdade e não deve ser apresentada como execução aprovada.

Os guards de hash/escopo, carregamento dos cinco PNGs antes de Main/save, UI/cobertura dinâmica31, save isolado e teardown permanecem. F8 segue apenas revisto no código: o smoke alterna via `_install`, não pressiona a tecla. Não reabro o aceite artístico de Run3/left, nem libero Run0, outras entradas W, catálogo normal ou publicação.

Próximo passo: coordenação executa parse e smokes headless/Windows em outputs novos, confere ausência de erros de loader e resultados de restauração/save/teardown, e envia os recibos para QA de execução. A tentativa01 continua preservada como recusa pré-Main.
