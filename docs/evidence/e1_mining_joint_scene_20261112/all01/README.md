# Oito direções no mesmo primeiro piso

O ensaio combina as apresentações de mineração em um Main e um World por sessão. O jogador caminha até cada minério do primeiro piso gerado da Mina da Aurora e aciona a picareta inicial por teclado. A ordem padrão termina no oeste e a alternada termina no leste. Cada direção recebe um gesto livre e um acerto. Os percursos preservam os relógios, a ocupação dos tiles e a resolução de recompensas.

As duas ordens corrigidas passaram em 32 gestos e 2.534 verificações sem janela, com 16 acertos, 16 gestos livres e seis quebras. O acerto oeste no cobre 2×2 em (30, 11) teve 1 px de vão no primeiro percurso. Um pixel de avanço visual fechou o contato depois da admissão pela regra da célula. A marca saiu em (987, 361,5), com os mesmos pés, custo de 4 de energia, HP 1→0 e uma recompensa. As 32 transações conservaram os campos nativos do controle. [Relatório comparado](follow01/native_joint_all_follow01.json) · [Arquivos](follow01/native_joint_all_follow01.zip)

A [primeira captura](render_counterexample01/receipt01.json) passou na lógica e foi reprovada pela renderização. Ao delegar o desenho das outras direções, a camada noroeste omitiu o parâmetro de cor e opacidade. As [pranchas de falha](render_counterexample01/impacto_livres_2x.png) registram o personagem ausente em alguns gestos. A correção passou a encaminhar todos os argumentos de desenho na cadeia combinada.

As duas capturas corrigidas passaram a 60 Hz. Cada ordem registrou 496 quadros com foco e o herói visível em todos. As pranchas mostram o quadro de impacto, e os GIFs incluem preparação, golpe e recolhimento. O ensaio é da picareta inicial. Na ordem padrão, o aviso de recompensa ainda cruza o personagem no sul e no oeste. Essa sobreposição segue em BL-011.04. [Ordem padrão](visual01/receipt01.json) · [Ordem alternada](visual02/receipt01.json) · [Oito acertos em movimento](visual01/oito_acertos_2x.gif)

## Reprodução

Execute na raiz original com o executável do Godot em `$godot`.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01'
python -B "$work/follow01/run_joint_all_follow01.py" --godot $godot --output test-results/e1_joint_all_novo
python -B "$work/follow01/archive_joint_all_follow01.py" test-results/e1_joint_all_novo --archive test-results/e1_joint_all_novo
python -B "$work/follow01/run_joint_all_follow01.py" --godot $godot --output test-results/e1_joint_all_visual_novo --gpu
~~~

O ensaio completo usa a picareta inicial e 60 Hz. O aceite conjunto dos níveis melhorados e dos demais minerais continua em revisão.
