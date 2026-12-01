# Avisos no controlador base com as poses preparadas

A [proposta reversível da barra e do aviso](../../e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01/production01/README.md) foi aplicada somente à cópia de ensaio do Main. Ela recebe os comandos preparados do mesmo quadro que desenha a ferramenta.

A comparação no primeiro piso com a picareta lunar preservou as oito ações, os eventos de entrada e o resultado de Continuar. A sessão capturou 248 quadros. Nas quatro quebras, o aviso apareceu no mesmo quadro de contato e ficou em uma faixa fora do corpo e das barras. A comparação norte também mostra as barras dos slimes deslocadas para baixo deles. O teste mantém a geometria assinada de cobre no ambiente isolado.

[Comparação gráfica](native01/avisos_2x.png) · [Recibo](native01/receipt01.json) · [Originais](native01/native_feedback01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112'
python -B "$work/feedback01/run_frame_feedback01.py" --godot $godot --output test-results/e1_frame_feedback_new --materials lunar --routes standard --gpu
python -B "$work/feedback01/archive_frame_feedback01.py" test-results/e1_frame_visual_new/lunar_standard test-results/e1_frame_feedback_new/lunar_standard test-results/e1_frame_feedback_archive_new
~~~
