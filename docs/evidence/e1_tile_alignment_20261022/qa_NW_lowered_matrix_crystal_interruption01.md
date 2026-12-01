Crystal01 permanece **FAIL**:4.710 verificações nativas,383 asserções falhas e699PNG. São278 falhas de foco; as demais incluem88 divergências de chave,12 de pending/contato e falhas de término/captura.

`copper_empty` tem159 quadros,71 extras: o segundo gesto fica emK3/0,333333s nos quadros67–158 e não termina. `lunar_empty` tem apenas12 quadros de idle,76 a menos, sem iniciar ação ou consumir token. O saldo é699=704+71−76. O campo declarado cycles=2 não pode ser usado como prova de dois gestos nesse caso abortado.

Li os originais copper_empty70/158 e lunar_empty11: todos mostram **Uma pausa**, com RGBA pré-encoder conferido nesses três. As fontes before/after/current e o teardown conferem. O relatório registra perda de foco e os pixels mostram pausa; isso sustenta uma coleta interrompida, mas não identifica quem tomou o foco nem a sequência externa completa. Não alego leitura visual ou auditoria de todos699PNG.

Não autorizei nova tentativa cega. Preservar este FAIL e os11jobs bons; GPU continua suspenso pela coordenação até esclarecimento do desktop. Nenhum motor, fonte, teste ou asserção foi alterado pelo QA. Não há aceite de arte, matriz ou publicação.
