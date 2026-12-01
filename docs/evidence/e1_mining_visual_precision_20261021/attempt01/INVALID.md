# Tentativa01 — preparação inválida, sem iniciar Godot

O coletor inicial buscava qualquer string res:// terminada em JSON no teste, incluindo o destino de saída `test-results/mining_visual_precision.json`, que ainda não existia. A cópia prévia falhou com FileNotFoundError nesse destino antes de gravar baseline/invocação ou iniciar Godot. As cópias parciais ficam preservadas; não constituem uma execução de testes.

A correção limita a coleta à constante WATCHED explícita e às próprias fontes do harness. O teste, runtime, fixtures e expectativas não foram alterados. Uma execução posterior terá nova raiz.
