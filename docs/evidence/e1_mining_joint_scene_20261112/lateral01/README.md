# Leste e oeste com o norte e as três vistas sul

O controlador privado reúne as cadeias já assinadas de leste e oeste sobre o [controlador das quatro direções](../north01/README.md). A sequência de herança aplica leste por faixas, empunhadura, rampa e níveis. Depois aplica oeste com apoio, alinhamento de pixel, solas fixas, níveis e o cobre comum. O topo usa os dois registros do mesmo cobre e prepara a rampa leste sem trocar de catálogo. Os seletores de cada vista continuam subordinados à sua própria direção.

As duas sessões antigas de quatro vistas passaram em suas ordens e reproduziram literalmente seus 16 casos. Os ensaios de leste 1×1 e 2×2 e oeste 1×1, 2×2 superior e 2×2 inferior reproduziram os 15 casos assinados a 60 Hz. Somando os sete ensaios, foram 31 casos e 9.904 verificações. A primeira adaptação ainda exigia exatamente quatro marcos e confundia a classe oeste final com o controlador antes de ativar a bancada. A segunda ajustou esses dois pontos na preparação do teste. O mesmo controlador executou ambas as tentativas. [Recibo](native_joint_lateral01.json) · [Relatórios](native_joint_lateral01.zip)

A rota adicional do conjunto das oito vistas encontrou um vão de 1 px num ponto oeste 2×2 entre as posições já assinadas. A [extensão de apresentação](west_follow01/README.md) é um sucessor privado do controlador das oito vistas. O ensaio padrão das oito vistas confirmou o acerto no mesmo ponto. A [bancada de integração](../all01/visual01/receipt01.json) conferiu o ciclo no percurso padrão a 60 Hz.

A matriz leste no lateral repetiu os quatro níveis em dois tamanhos e três posições a 60 Hz. Foram 24 casos e 11.836 verificações. Os seis saves de níveis aprimorados diferiram apenas no contador dos recibos privados de financiamento, porque a matriz anterior também rodava a 30 Hz antes da mesma rota de 60 Hz. A comparação normalizou só esse contador e preservou todos os demais campos dos saves e da partida. O oeste completo foi repetido na cadeia conjunta corrigida. [Leste](native_joint_east_tiers01.json) · [Oeste](west_follow01/native_joint_west_follow01.json)

## Materialização e ordem

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/lateral01'
python -B "$work/prepare_lateral01.py"
python -B "$work/run_lateral02.py" --godot $godot --output test-results/e1_joint_lateral_replay01 --jobs 2
python -B "$work/archive_lateral01.py" test-results/e1_joint_lateral_replay01 --output-prefix test-results/e1_joint_lateral_replay01/receipt
~~~

O [manifesto](sources01.json) lista 568 fontes, a origem assinada de cada camada e sua ordem. O topo é `res://tests/review_main_mining_joint_lateral01.gd`, SHA `003cf59c32332c416632777df1cbef604578924b23861f0868407028f51070b2`. O gerador confere e materializa os arquivos privados em `tests/`. O sucessor de integração pode herdar esse topo e incluir o manifesto em sua própria verificação.
