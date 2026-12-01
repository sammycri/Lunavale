# Cobre compartilhado nas vistas sul e sudoeste

As poses existentes foram testadas na mina gerada com os dois PNGs de cobre já usados nos pilotos leste e oeste. Foram 36 gestos a 30, 60 e 144 Hz. Houve 24 acertos com um efeito, dano de 1 HP e custo de 4 de energia, e 12 gestos livres sem custo. A prova de visibilidade a 60 Hz confirmou que a cabeça de metal parecia encostar nos quatro gestos livres, mesmo após aplicar a ordem em que o cenário e o herói eram desenhados. [Recibo](receipt01.json)

O diagnóstico mediu 99 translações fixas do quadro de contato em cada posição, mantendo os alvos e a seleção. A primeira solução sul encontrada na amostra movia o quadro inteiro 7 px para cima. Esse deslocamento do corpo ficou em bancada diagnóstica. A vista sul pede uma nova projeção da picareta e dos braços com apoio estável. Para sudoeste, o menor ajuste foi 2 px para a esquerda e 2 px para cima. Na candidata, apenas as mãos e a ferramenta recebem o deslocamento. A camada do corpo e dos pés continua fixa. O ponto do efeito usa a mesma projeção desenhada.

A candidata sudoeste passou em 18 gestos sem janela e seis capturas em janela. A cabeça tocou a pedra nos 16 acertos, um efeito por acerto, e ficou afastada nos oito gestos livres. Os dois tamanhos conservam a seleção original, o HP, as células, a colisão e o custo. A prancha permite conferir o encaixe das mãos no quadro de impacto. [Quadros a 2×](sudoeste_apoio_2x.png) · [Relatórios e capturas](native_s_sw_shared01.zip)

O resultado vale para a picareta inicial e as rotas observadas. As artes compartilhadas e a versão normal ficaram preservadas. A expansão depende do aceite do ciclo inteiro e dos demais níveis.

A primeira captura do ciclo inteiro mostrou uma preparação curta e a ferramenta sumindo cedo na recolha. A segunda uniu o impacto corrigido ao ciclo de oito poses já revisado. A picareta aparece mais cedo e continua na mão durante a passagem de volta à cintura. As novas rodadas conferiram 186 quadros em seis gestos a 60 Hz, três em cada tamanho de cobre. O mesmo ciclo passou mais 18 casos a 30, 60 e 144 Hz, com doze impactos e seis gestos livres sem contato. [Ciclo 1×1](sudoeste_ciclo02_2x.gif) · [Ciclo 2×2](sudoeste_ciclo03_2x.gif) · [Recibo 1×1](cycle_receipt02.json) · [Recibo 2×2](cycle_receipt03.json) · [Ciclo anterior](sudoeste_ciclo01_2x.gif)

## Reprodução

A bancada usa as fontes congeladas dos pilotos [sul](../e1_mining_S_fixed_anchor_20261111/root_review01.json) e [sudoeste](../e1_mining_SW_fixed_gesture_20261111/root_review01.json), com a versão normal da sinalização da Mina da Aurora. Use o executável da bancada e uma saída inédita.

~~~powershell
$work = 'docs/evidence/e1_mining_s_sw_shared_20261112'
python -B "$work/run_s_sw_shared01.py" --godot $godot --output res://test-results/e1_s_sw_novo
python -B "$work/run_s_sw_shared01.py" --godot $godot --output res://test-results/e1_s_sw_deslocamentos_novo --translations
python -B "$work/run_s_sw_shared01.py" --godot $godot --output res://test-results/e1_sw_apoio_novo --view down_left --planted-sw
python -B "$work/run_s_sw_shared01.py" --godot $godot --output res://test-results/e1_sw_ciclo_novo --view down_left --size 1x1 --planted-sw --gpu --full-cycle --extended-sw
~~~
