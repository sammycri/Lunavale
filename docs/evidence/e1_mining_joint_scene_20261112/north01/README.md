# Quatro direções no mesmo primeiro piso

A candidata reúne sul, sudeste, sudoeste e norte no mesmo controlador de mineração, com a mesma instância de Main e do primeiro piso gerado. Os dois percursos mantêm as ordens da [prova sul](../README.md) e depois caminham até uma face norte real. A picareta inicial faz um gesto livre e um acerto em cada orientação. O cobre 2×2 chega ao norte já com 1 HP em um percurso. O outro usa uma pedra 1×1 diferente, em (31, 5), com passagem livre pelo sul.

As duas sessões passaram 16 gestos em 1.590 verificações. Os oito acertos deixaram marca, os oito gestos livres ficaram sem custo e três quebras concederam recompensa uma vez. Os 12 gestos das três vistas do controle mantiveram célula, pés, energia, dano e efeito. O arquivo guarda também a primeira tentativa, que fez a aproximação norte pela posição incorreta. A revisão reutilizou as posições de partida assinadas do teste norte. [Relatório](native_joint_four01.json) · [Provas nativas](native_joint_four01.zip)

Este ensaio usa 60 Hz, picareta inicial e progresso isolado. A [troca para cobre, ferro e lunar durante o percurso](../../e1_mining_SE_bevel_20261111/common_art01/phase02/tiers01/joint01/README.md) foi validada para sudeste com as outras duas vistas sul. A integração das oito direções segue em produção.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/north01'
python -B "$work/run_joint_four01.py" --godot $godot --output test-results/e1_mining_joint_four_novo
python -B "$work/archive_joint_four01.py" test-results/e1_mining_joint_four_novo --archive test-results/e1_mining_joint_four_novo
~~~
