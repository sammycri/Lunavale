# Fonte02 — janela principal e aquisição inicial de foco

GPU01 foi retida antes de frame0: `root.hide()` emitiu `Can't change visibility of main window.` e não houve foco inicial. A recusa e os snapshots83561/521d/f8ce estão preservados em `tier_pilot_composition01_GPU_root`. Isso é falha da bancada01; não atribuí interferência ao usuário ou a outro aplicativo. O gate de revisão de fonte01 não aprova essa execução gráfica.

Fonte02 altera somente `tests/playtest_mining_tier_pilots.gd`: remove `root.hide()`/`root.show()` e corrige a promessa de preflight. O motor já criou a janela principal; validamos os dados **antes de popular a bancada**, sem tentar esconder a Window principal.

Após criar o Board, a captura solicita primeiro plano da própria janela e aguarda cinco amostras consecutivas de foco a50ms, com prazo de5000ms, seguindo o padrão do capturador Mainv2. A sequência permanece no idle congelado durante essa aquisição. Trace/resultado de aquisição são gravados no relatório. Timeout preserva a pasta e um `report_aborted01.json` com razão `initial_focus_timeout`, sem iniciar o ciclo. Depois da aquisição permanecem as duas verificações de foco por frame; qualquer falha observada aborta a coorte. O foco continua amostrado, **sem latch sticky de focus_exited**; não foi ampliado silenciosamente esse escopo.

O loader521d, SemanticRenderer, corpos, doze painéis, sessenta bindings, clock, ferramentasPNG e fontes congeladas não mudaram. `manifest_pending02.json` copia integralmente o manifesto01, alterando só o pin do script da bancada; o original permanece intacto. `playtest_mining_tier_pilots_source02.gd` é o snapshot da nova fonte para re-QA.

O teste de contrato02 é inspeção de dados/delta emPython, sem parser ou motor. Positivo gráfico, timeout, perda de foco e negativas reais não foram executados por esta correção. A root fará parse/validação/captura somente depois do novo parecer de fonte. Materiais finais e expansão continuam retidos; nenhum novo renderAI/nativo foi chamado e o requestW7 permanece congelado.
