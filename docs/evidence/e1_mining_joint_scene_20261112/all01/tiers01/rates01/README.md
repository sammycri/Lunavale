# Relógios do gesto no percurso de oito vistas

A caminhada até a posição de cada gesto usa o driver de entrada a 60 Hz. Assim que o jogador aciona a picareta, a bancada muda a frequência de atualização da ação e da recuperação. O gesto livre, a admissão, o golpe e o retorno mantêm a entrada real por teclado e o mesmo primeiro piso.

A primeira tentativa também mudou a frequência da navegação. A quantização do driver impediu que ele convergisse para alguns pontos a 30 Hz e a rodada foi retida. O sucessor conserva a trajetória de entrada e varia a frequência no gesto. [Contraprova](path_driver_counterexample01.json)

A matriz passou nos quatro níveis e nas duas ordens. Foram 128 gestos em cada frequência, com 64 acertos e 48 quebras. As oito vistas mantiveram a célula, o efeito de contato, o débito de quatro de energia no acerto e o custo zero no vazio. São resultados sem janela. [30 Hz](30hz/native_joint_all_tiers01.json) · [60 Hz](../native_joint_all_tiers01.json) · [144 Hz](144hz/native_joint_all_tiers01.json)

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/rates01/run_joint_all_rates01.py" --godot $godot --output test-results/e1_tiers_30_novo --rate 30
python -B "$work/archive_joint_all_tiers01.py" test-results/e1_tiers_30_novo --rate 30 --output test-results/e1_tiers_30_revisao
~~~
