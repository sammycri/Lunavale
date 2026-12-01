# Retângulos gerados e acesso no Main normal

O [harness histórico](../e1_tile_alignment_20261022/stone_rectangle_harness01.md) percorreu dez posições de cada forma em uma arena de pedra autorada. As quatro provas CPU de 24/10 usaram Main `90904303…`. As matrizes tiveram 19.243 e 22.763 verificações, e as depleções separadas tiveram 407 por forma. Naquelas depleções, a mina forneceu o terreno V1 e o teste colocou os recursos de estudo. [Arquivos históricos](../e1_closure_20261024/runtime_archives01)

O V2 herda de V1 os materiais das jazidas. No primeiro piso, os retângulos gerados são de cobre. O [handoff de fontes](../../../assets/art/tile_resources_v1/large_family01/rectangular_sources_handoff02.json) indica `stone_2x1/take01` e `stone_1x2/take02`. A primeira fonte 1×2 foi retida e ficou fora da bancada. As duas fontes vigentes foram compiladas e resolvidas no Main normal com reservas 64×32 e 32×64. Essa consulta não insere pedras nem vincula as imagens de pedra ao cobre.

O [ensaio headless](native_review01.json) abriu título e prólogo por input e entrou por cenário controlado no spawn gerado do piso 1. `Game.select_dungeon_generation` recebeu V2 com cobre 1×1, 2×1 e 1×2. Main `74167b3a…` selecionou a picareta publicada. A comparação confirmou o piso, a posição inicial, os recursos e os inimigos gerados. A navegação usou o caminho e a linha de visão reais para escolher as posições externas. Inimigos continuaram ativos.

Passaram 302 verificações, 30 aproximações e 3.224 eventos de entrada. Para 2×1, 14 posições externas cobriram as oito vistas do mesmo depósito. Para 1×2, 11 posições no primeiro depósito cobriram sete vistas e um segundo depósito forneceu o acesso sul. A matriz não simula acesso de um lado bloqueado. Em ambas as formas, dois golpes em células diferentes reduziram o mesmo HP de 2 para 1 e de 1 para 0. Cada golpe debitou quatro de energia. Cada depleção concedeu um cobre e oito XP, manteve os vizinhos e liberou as duas células para travessia por input. [Logs e relatório completos](native_rectangles01.zip)

O compilador reuniu oito fontes próprias no mesmo catálogo de bancada. A consulta ao gerador V2 identificou quais combinações ainda carecem de arte própria. Faltam cobre 2×1 e 1×2, ferro 2×1, 1×2 e 2×2, e cristal 2×1, 1×2 e 2×2. As oito fontes disponíveis têm aprovação de publicação pendente. A lista descreve as combinações que o gerador aceita. [Inventário compilado](mineral_footprint_inventory01.json)

## Reprodução

Materializar o [teste](test_generated_rectangles_normal01.gd.txt) em `tests/test_generated_rectangles_normal01.gd` e usar uma saída inédita.

```powershell
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_generated_rectangles_normal01.gd --mode headless --timeout 240 --output res://test-results/e1_generated_rectangles_repeat01
```

Para repetir o inventário, materialize [a consulta](test_mineral_footprint_inventory01.gd.txt) em `tests/test_mineral_footprint_inventory01.gd` e rode o mesmo comando com esse script e outra saída.

A evidência cobre o seed padrão, o piso 1, a picareta inicial e atualizações de 60 Hz. A geometria de cobre gerada foi testada com a apresentação normal disponível. Arte própria de cobre retangular, contato óptico, captura GPU, persistência dessas depleções após Continuar e descoberta humana continuam fora do escopo.
