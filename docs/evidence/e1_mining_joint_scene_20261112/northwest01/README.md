# Noroeste no percurso integrado

O controlador incorpora o [recolhimento noroeste validado](../../e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/visual01/recovery01/README.md) à [sessão de quatro direções](../north01/README.md). O noroeste reutiliza as superfícies do catálogo de cobre comum da sessão. Cada percurso repete as quatro direções anteriores e depois percorre a face sudeste de uma pedra 1×1, com o herói voltado a noroeste.

Passaram 20 gestos e 1.858 verificações em duas sessões a 60 Hz. Os 16 gestos do controle preservaram o ponto de impacto e as transações. Os 112 quadros ativos do noroeste usaram a pose prevista para gesto livre ou admitido. A preparação desta bancada também encaminha a cor e a opacidade para as outras direções, correção encontrada na [captura posterior das oito](../all01/render_counterexample01/receipt01.json). [Relatório](native_joint_five01.json) · [Provas nativas e tentativa inicial](native_joint_five01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/northwest01'
python -B "$work/run_joint_five01.py" --godot $godot --output test-results/e1_joint_five_novo
python -B "$work/archive_joint_five01.py" test-results/e1_joint_five_novo --archive test-results/e1_joint_five_novo
~~~
