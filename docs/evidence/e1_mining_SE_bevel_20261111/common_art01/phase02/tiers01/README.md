# Sudeste com os quatro níveis de picareta

A bancada estende a [pose de contato e o gesto livre](../README.md) da picareta inicial aos quatro níveis. As cinco poses usam os atlas assinados de cada material, com a mesma geometria, duas empunhaduras e os mesmos tempos. No impacto, a pose anterior é recomposta com a arte do nível capturado pelo comando. No último quadro, a ferramenta fica oculta como previsto pelo clipe.

Os dois tamanhos de cobre foram testados a 30, 60 e 144 Hz com a picareta inicial, de cobre, de ferro e lunar. Os 72 gestos passaram em 10.242 verificações. Os 48 acertos tocaram a pedra, deixaram uma marca e custaram quatro de energia. Os 24 gestos livres ficaram sem custo, dano ou marca. As 36 quebras liberaram apenas a reserva atingida, concederam um cobre e oito XP. O arquivo compara as 336 amostras de aproximação, os pés, a célula e o ponto de efeito com o controle anterior. O deslizamento posterior à batida permanece registrado na inicial, cuja pedra ainda está de pé. [Matriz](native_se_tiers02.json) · [Provas nativas](native_se_tiers02.zip)

A [captura em janela da lunar no cobre 2×2](visual01/receipt01.json) verifica os 93 quadros dos três ciclos completos. [Prévia a 2×](visual01/ciclo_se_lunar_2x2_2x.gif) · [Quadros do golpe livre](visual01/livre_se_lunar_2x2_2x.png). A captura anterior da [picareta inicial](../visual01/receipt01.json) usa a mesma forma de impacto. Os demais recortes gráficos e a integração às oito direções seguem em revisão.

## Reprodução

Execute da raiz original com o executável do Godot em `$godot`.

~~~powershell
$work = 'docs/evidence/e1_mining_SE_bevel_20261111/common_art01/phase02/tiers01'
python -B "$work/run_se_tiers02.py" --godot $godot --output test-results/e1_se_tiers_nova
python -B "$work/archive_se_tiers02.py" test-results/e1_se_tiers_nova --archive test-results/e1_se_tiers_nova
python -B "$work/run_se_tiers_visual02.py" --godot $godot --output test-results/e1_se_visual_nova --archive test-results/e1_se_visual_nova/revisao --material lunar --size 2x2
~~~
