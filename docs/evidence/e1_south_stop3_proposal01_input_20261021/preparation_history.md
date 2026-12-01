# Preparação

A primeira tentativa de copiar/adaptar os helpers próprios usou Python inline com aspas inadequadas no PowerShell. O parser recusou o comando antes de executar qualquer gravação ou abrir Godot; não há resultado funcional dessa tentativa. A preparação foi passada para `prepare_helpers.py`, que mantém código e strings sem escaping entre shells. O controlador e a candidata ficaram intactos. Nenhum teste, tolerância, PNG ou metadado foi modificado.
