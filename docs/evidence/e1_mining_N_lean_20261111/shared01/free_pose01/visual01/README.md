# Captura contínua do golpe ao norte

Bancada privada de 60 Hz com picareta inicial e cobre comum. Cada reserva usa a aproximação esquerda assinada. São três gestos por reserva, com 33 quadros consecutivos por gesto, desde o repouso até o repouso seguinte. A janela original mede 960×540. O recibo confere o foco e a posição dos pés em todos os quadros, as cinco poses em ordem de execução, os 198 hashes dos PNGs e os resultados de seleção, energia, HP e efeito da matriz. O ZIP guarda os laudos e 54 quadros originais. Os GIFs preservam todos os quadros das capturas em recortes da janela ampliados a 2× por vizinho mais próximo, com intervalo de 66 ms para inspeção.

## Conferência antes da captura

O PNG do quadro livre contém os mesmos 224 pixels opacos de apoio que o quadro admitido, nas mesmas posições. Os pontos das duas palmas mudam de (31,22)/(33,16) para (30,28)/(32,22) no atlas nativo e preservam o RGBA. No gesto real de centro, o vetor da ponta K1→K2 é aproximadamente (−5,18) px nos dois tamanhos. K2→K3 continua para baixo e à direita, aproximadamente (1,3) px no 1×1 e (2,3) px no 2×2. A primeira transição é a mais longa, comparada aos 13 px verticais anteriores. A captura permite julgar a leitura da descida e do recolhimento em sequência. [Laudo da bancada anterior](../native_north_free01.json)

## Resultado em janela

Os seis gestos da picareta inicial passaram na prova de K2. Nos 198 quadros, a revisão visual encontrou a picareta sobre a pedra na preparação K0/K1 de ambos os gestos livres. A medição por pixel registrou 43/14 px de aço sobre o 1×1 e 40/22 px sobre o 2×2. O [ajuste da preparação](../windup01/README.md) zerou a sobreposição nesses mesmos percursos. [Originais do controle](capture01/receipt01.json) · [Análise](capture01/windup_receipt01.json)

## Comandos

A partir da raiz, com a área de trabalho livre e a bancada gráfica disponível.

~~~powershell
$work = 'docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/visual01'
python -B "$work/run_north_visual01.py" --prepare-only
python -B "$work/run_north_visual01.py" --godot $godot --output test-results/e1_north_free_visual01
~~~

`--prepare-only` gera o teste e valida os hashes sem abrir o motor. O segundo comando captura 1×1 e depois 2×2. A partir das mesmas capturas salvas, o comando abaixo reconstrói os GIFs, a prancha e o recibo sem abrir a janela.

~~~powershell
python -B "$work/run_north_visual01.py" --archive-only --output test-results/e1_north_free_visual01 --archive test-results/e1_north_free_visual01/review02
~~~
