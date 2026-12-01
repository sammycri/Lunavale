# Barra do inimigo durante a mineração

Na prova leste com a picareta lunar, a barra acima do slime cruzava a cabeça do herói. A candidata privada aplica o mesmo posicionamento usado pela espada quando a picareta está selecionada ou com gesto ativo na mina. Ela reserva espaço para o corpo, a ferramenta e a marca do impacto. A barra do slime em primeiro plano passa para baixo do próprio inimigo. A cifra de dano recebido mantém a apresentação anterior.

O percurso lunar com a candidata preservou literalmente as 16 ações e os eventos de entrada do controle. Verificamos 992 originais nos dois percursos. A comparação de pixels antes, durante e após o impacto confirma a barra inteira 49 px abaixo da posição anterior e zero pixels restantes da barra no retângulo sobre o herói. Os oito avisos de minério mantiveram sua duração. A prova gráfica de interseção cobre o leste. [Comparação](visual01/barra_leste_2x.png) · [Recibo](visual01/receipt01.json) · [Originais](visual01/native_samples01.zip)

A candidata ainda depende da integração no controlador normal e da revisão conjunta de BL-011.04.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01/notice01/bars01'
python -B "$work/run_joint_bars01.py" --godot $godot --output test-results/e1_tiers_bars_novo --materials lunar --routes standard --gpu
python -B "$work/archive_joint_bars01.py" test-results/e1_tiers_bars_novo/lunar_standard test-results/e1_joint_tiers_notice_visual01/lunar_standard test-results/e1_tiers_bars_revisao
~~~
