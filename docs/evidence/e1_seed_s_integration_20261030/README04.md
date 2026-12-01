# Semear S — sucessor Main04

Corrige os dois defeitos visuais concretos registrados pela revisão03: grão sem estoque e muda aparecendo antes da chegada do grão. Preserva03 e seus49 pins nativos históricos; o novo freeze explicita somente a transição legítima deMainC1 para o hook central5321d2…, com snapshots antes/depois e recibo. Nenhum PNG, fixture, ciclo, Game, evento ou custo mudou.

Body02 recebe presença capturada e filtra somente grão segurado/voo. Mainreview02 lê a espécie pendente e sua contagem antes de chamar a transação nativa; só captura presença/célula/região/seq/plantio anterior quando ela tem sucesso. Um começo recusado preserva a captura. Contato e consumo continuam160ms. A última semente1 consumida mantém o grão original até250ms; o gesto seguinte comestoque0 tem corpo/tempo normais semgrão. Nenhuma reserva ou consumo extra foi introduzido.

O override `draw_crop` depende do hook normal central e omite apenas a nova muda desta célula/espécie/seq/região enquanto o **próprio BodyPose.grain.visible** indica seu voo. Não duplica relógio nem regra de arredondamento. Mudas preexistentes/outrascélulas sempre delegam. Pausa congela a phase; cancelamento/mapa/título liberam qualquer planta lógica para o desenho normal. Não há cópia deMain._draw.

Harness04 mantém24 casos e sete guardas originais e acrescenta oitavo grupo: última-semente1→contato0, tentativas APIrecusadas antes/depois da depleção, pausa pós-contato, muda vizinha preexistente e gesto seguinte0. Registra per-frame3camadas de corpo mais somente grãos disponíveis, presença congelada, plantio lógico separado do adiamento visual. O novo grupo também tem capturasGPU originais por atualização, além dos oito casos60Hz antigos. Asserções antigas de ação/tempo/chave/energia/inventário e save permanecem.

Carregamento deMain continua deferred depois deGame com validações de setup03, impedindo a cascata antiga. O novo freeze conserva todos os demais47 pins do predecessor48 sem mudança; inclui Body02/Mainreview02/harness04, QA03 e recibo central da alteração deMain. Nenhuma engine executada pelo autor, compilação ainda não confirmada.

```
--path . --headless --script res://tests/test_seed_south_current04.gd -- --evidence-root=res://test-results/e1_seed_s_current_20261030/headless04/native
--path . --script res://tests/test_seed_south_current04.gd -- --capture --evidence-root=res://test-results/e1_seed_s_current_20261030/gpu04/native
```

Próximo gate: execução central e revisão independente das correções com último estoque0 e depois sem estoque, presença da nova muda no pouso, cancelamentos e todas as regressões. Não aprova as outras sete vistas nem publicação normal.
