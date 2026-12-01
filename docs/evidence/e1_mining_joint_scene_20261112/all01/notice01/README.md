# Aviso de recompensa no percurso de oito vistas

O aviso anterior podia cobrir o rosto e o corpo do herói ao quebrar cobre no sul e no oeste. O controlador privado reaproveita o aviso estável de [mineral_notice01/stability01](../../mineral_notice01/stability01/README.md) sobre o [percurso de oito vistas com a correção oeste](../follow01/native_joint_all_follow01.json). A colocação reserva espaço para os pixels do corpo e da picareta na pose efetivamente desenhada, inclusive a ponte do sul, o contato corrigido do oeste e sua recuperação. O aviso sobe na faixa reservada e usa o cartão de HUD do piloto anterior quando necessário. A transação continua sendo a da cena. [Fontes conferidas](sources01.json)

As duas ordens percorrem 16 gestos cada, um livre e um com alvo em cada direção. A comparação com a prova anterior confirmou igualdade integral dos 32 resultados por ação e dos 5.030 eventos de entrada. Cada ordem teve três quebras nativas, S, NW e W. As quatro execuções verificaram 8.790 condições no total. Nas duas execuções headless, as 426 amostras cobriram os seis avisos da emissão à expiração. A variante antiga cruzava o envelope do herói em 71 de 71 amostras no S e no W da ordem padrão, e em 54 de 71 no S e 21 de 71 no W da ordem alternada. A variante reservada passou nas seis ocorrências.

Em janela a 60 Hz e 960×540, os 992 PNGs tiveram foco, dimensões e SHA-256 conferidos. Os seis avisos exibiram texto no primeiro quadro de quebra, com 79 a 131 pixels de glifos na caixa. No quadro imediatamente anterior, a mesma região tinha zero pixels da cor do texto. O ZIP conserva os seis pares de quadros da candidata, os seis impactos correspondentes do controle e os relatórios integrais. [Comparação em imagens](capture01/aviso_sul_oeste_2x.png) · [Recibo](capture01/receipt01.json) · [Originais](capture01/native_joint_notice01.zip)

A prova integrada cobre a picareta inicial em piso gerado. A verificação compacta e por toque consta na [prova do aviso estável](../../mineral_notice01/stability01/README.md). A montagem de oito vistas continua privada.

## Reprodução

Com a pilha assinada de [follow01](../follow01/native_joint_all_follow01.json) já materializada e o console do Godot em `$godot`, execute a partir da raiz:

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/notice01'
python -B "$work/run_joint_notice01.py" --godot $godot --output test-results/e1_joint_notice_headless_replay01
python -B "$work/run_joint_notice01.py" --gpu --godot $godot --output test-results/e1_joint_notice_gpu_replay01
python -B "$work/archive_joint_notice01.py" test-results/e1_joint_notice_headless_replay01 test-results/e1_joint_notice_gpu_replay01 test-results/e1_mining_joint_all_visual02 --archive test-results/e1_joint_notice_archive_replay01
~~~

O arquivador usa os PNGs do controle gráfico original em `e1_mining_joint_all_visual02` e confirma seus relatórios com os hashes dos recibos de [visual01](../visual01/receipt01.json) e [visual02](../visual02/receipt01.json).
