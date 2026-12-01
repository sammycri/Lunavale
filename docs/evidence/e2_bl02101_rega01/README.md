# Leitura do contato da rega nas vistas de costas

23/11/2026 · Godot Compatibility no Windows, recortes em escala nativa. No norte, o corpo pode encobrir o fio de água entre o regador e o solo. Os respingos agora aparecem nos lados do broto, na camada do chão, e desaparecem junto ao efeito de contato.

A referência e a prévia passaram 48 casos cada em seis direções e quatro tiers. O teste mira a célula vizinha com o mouse. Nas vistas norte, nordeste e noroeste com rega válida, a diferença de pixels fica dentro da célula regada. A diferença começa após os 210 ms do contato e desaparece até a recuperação. Os ensaios no vazio e as três vistas do sul correspondem à referência nos 17 recortes de cada ciclo.

[Comparação em escala nativa](01_comparacao.png) · [Matriz dos 816 pares de recortes](matriz.json) · [Teste `--watering-profiles`](../../../tests/test_e2_farm_tool_profiles.gd)

O teste integrado em janela repetiu a rota por toque simulado, incluindo os dias de cultivo, a reposição de sementes e o retorno da Aurora pelo segundo piso após recarregar a partida. [Rota integrada](../../../tests/test_e2_touch_story.gd)

Esta entrega trata da leitura do contato atrás do herói. A revisão artística das demais ferramentas e proporções segue no BL-021.01. [Backlog](../../21_backlog_producao.md#bl-02101-corrigir-proporção-e-contato-das-ferramentas-norte-e-sul)
