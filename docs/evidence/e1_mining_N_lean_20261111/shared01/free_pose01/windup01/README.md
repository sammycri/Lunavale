# Preparação do golpe livre ao norte

A captura da [versão anterior](../visual01/capture01/windup_receipt01.json) encontrou aço desenhado sobre a rocha durante as duas poses de preparação do golpe livre. No 1×1, foram até 43 pixels em K0 e 14 em K1. No 2×2, 40 e 22. O impacto lógico continuou recusado e os quadros do contato até o repouso ficaram limpos.

A nova preparação mantém o aço ao lado do ombro direito. K0 começa com uma mão e a picareta mais inclinada. K1 aproxima a segunda mão e fecha o ângulo antes da descida. As duas poses usam o perfil encurtado em perspectiva que já existe no atlas de cada material. A arte das palmas e os pixels inferiores de apoio foram preservados. O movimento em K2 e o recolhimento continuam na mesma posição. Os golpes admitidos mantêm todas as poses, seleção e efeito.

As [capturas da candidata](capture01/receipt01.json) repetiram os seis gestos com picareta inicial, incluindo um livre e dois acertos por reserva. A [comparação por pixel](capture01/windup_receipt01.json) registrou zero aço sobre a pedra nos 66 quadros dos dois gestos livres. As duas passagens em janela verificaram 198 quadros a 60 Hz. Nos 132 quadros com golpe admitido, o recorte que contém personagem e pedra ficou idêntico ao do controle. Os quatro acertos mantiveram o contato e a marca. [Prévia 1×1](capture01/ciclo_norte_1x1_2x.gif) · [Prévia 2×2](capture01/ciclo_norte_2x2_2x.gif)

A prova sem janela passou 11.362 verificações com os quatro níveis da picareta. Comparou 30 acertos com a execução anterior e mediu as duas poses de preparação de 21 gestos livres, incluindo as seis posições de borda já encontradas na caminhada. A menor abertura registrada foi de 1 px. As 18 quebras e as nove retomadas por Salvar/Continuar preservaram o resultado. A captura em janela cobre a picareta inicial. A revisão das oito direções em conjunto continua pendente. [Matriz](native_north_windup01.json) · [Relatórios nativos](native_north_windup01.zip)

## Reprodução

Com o executável do Godot em `$godot`, execute a partir da raiz.

~~~powershell
$work = 'docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/windup01'
python -B "$work/run_windup_native01.py" --godot $godot --output test-results/e1_north_windup_matrix_nova --archive test-results/e1_north_windup_matrix_nova
python -B "$work/run_windup_visual01.py" --godot $godot --output test-results/e1_north_windup_visual_nova --archive test-results/e1_north_windup_visual_nova/revisao
~~~

Acrescente `--control test-results/e1_north_free_visual01` ao comando de captura para comparar os quadros de acerto com o [controle](../visual01/README.md).
