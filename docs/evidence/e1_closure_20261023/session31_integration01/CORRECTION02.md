# Fonte02: correção da comparação dos números do gate

A fonte01 `0774fa3c…b0234` foi retida após o smoke headless01 executado pela root recusar Run3 antes de Main: `Entrada de corrida fora do gate: run_stop_w3`. Seu snapshot está em `playtest_animation_source01.gd`; o console original foi copiado integralmente para `headless_attempt01_console.txt`. A revisão favorável da fonte01 não transforma essa execução falha em aceite de integração.

A comparação direta entre `approved_controller_sources` lido do JSON e `[int(3)]` estava incorreta. A root executou `array_type_probe01.gd` em Godot4.7.2: elemento JSON tipo3 (`float`), literal tipo2 (`int`), igualdade de arrays falsa, igualdade escalar verdadeira. Esse resultado confirma a causa concreta da recusa. O probe e seu console estão pinados em `source_witness02.json`; o autor da correção não executou motor.

Fonte02 SHA `17b95810c49b668aeff004db229e1a687250668af11085fe78b16c96915d3f77` substitui apenas essa comparação. A lista precisa ser um `Array` com exatamente um item. O item deve ser `TYPE_INT` ou `TYPE_FLOAT`, finito, integral e exatamente3. A mesma validação vale para `source_frame` do gate e do candidato, sem truncamento por `int()`. Assim3 e3.0 são aceitos; string, booleano, fração, NaN, infinito, outro índice e listas vazias/múltiplas são recusados. O gate/candidato não foram alterados.

`audit_source02.py` verificou as31 definições idênticas à fonte01, as30 fontes e clips antigos intactos e reconstrução exata da fonte01 ao remover somente o helper e a substituição do guard. Seu modelo CPU de16 casos expressa o contrato numérico; não substitui execução GDScript. A fonte02 foi copiada para `playtest_animation_source02.gd`. `source_witness02.json` tem SHA `d8aefe4502413ae976e2344e3365c56e90c4a7ae675cf9162397a0624fdd5814`.

Parse, novo headless em saída inédita, Windows smoke e re-QA de fonte permanecem tarefas coordenadas pela root. Nenhum aceite runtime, publicação ou nova cobertura temporal é declarado por esta correção.
