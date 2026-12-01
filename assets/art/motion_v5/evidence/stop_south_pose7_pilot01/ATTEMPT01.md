# Primeira tomada — erro de caminho do log

A Godot desenhou180quadros e o harness terminou, mas a invocação passou `--log-file res://test-results/...`. A opção CLI espera caminho nativo e emitiu ERROR antes da inicialização. Esta tomada permanece preservada, sem aceite como execução limpa. Nenhum fonte de jogo ou PNG foi alterado para corrigir isso. O reteste usa somente outro caminho nativo de log e diretório de evidência novo.
