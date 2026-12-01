# Mudança de direção e nível no mesmo percurso da mina

Cada ensaio começa com a picareta inicial e percorre sul, sudeste e sudoeste na mesma instância de Main e do primeiro piso da Mina da Aurora. Os ensaios repetem as duas ordens do [controle anterior](../../../../../e1_mining_joint_scene_20261112/README.md). Após as três orientações, o jogo processa a melhoria de equipamento na história isolada. O jogador volta à pedra restante e repete um golpe livre e um acerto a sudeste, no 2×2 ou no 1×1 conforme a ordem.

As seis histórias passaram 48 gestos e 5.412 verificações. Os 36 gestos iniciais repetiram posição, célula, energia, dano e ponto de efeito do controle. As seis melhorias usaram o atlas do nível comprado, alternando cobre, ferro e lunar. Os acertos finais esgotaram a pedra com um único efeito e uma única recompensa. Cada sessão restaurou o progresso original. [Relatório](native_southern_tier_route02.json) · [Provas nativas](native_southern_tier_route02.zip)

A prova é sem janela, a 60 Hz, com apenas três vistas no mesmo controlador. Ela libera a inclusão da fonte sudeste no próximo ensaio conjunto. A revisão gráfica e a validação das oito vistas ainda fazem parte de BL-007.08 e BL-011.04.

## Reprodução

Execute da raiz original com o executável do Godot em `$godot`.

~~~powershell
$work = 'docs/evidence/e1_mining_SE_bevel_20261111/common_art01/phase02/tiers01/joint01'
python -B "$work/run_southern_tier_route02.py" --godot $godot --output test-results/e1_se_tier_joint_novo
python -B "$work/archive_southern_tier_route02.py" test-results/e1_se_tier_joint_novo --archive test-results/e1_se_tier_joint_novo
~~~
