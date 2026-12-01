# Preparação livre do golpe nordeste

Esta revisão altera apenas K0 e K1 do balanço nordeste sem alvo admitido. A mão que segura o cabo inicia a preparação pela lateral do corpo. A segunda se aproxima e segura o cabo em K1. As mãos baixam antes de K2, que conserva a posição, a orientação e o tempo validados antes. O recorte compacto `ne_contact` é o original assinado de cada material, aplicado como objeto rígido. O controlador usa o atlas do personagem para o tronco, a cabeça e o apoio, e redesenha as duas mangas e palmas com a paleta do corpo. Os pixels a partir da linha nativa 43, incluindo os pés, são conferidos contra o atlas a cada montagem.

A primeira preparação usa rotação de 1,95 rad e deslocamento de (+3, +9) px. Em K1, o ângulo passa a 1,55 rad e o deslocamento a (0, +11) px. O [ensaio geométrico](geometric_windup02.json) conferiu as regiões exatas de metal e contorno dos quatro materiais, incluindo bordas e vértices, em 1.120 combinações de 140 posições livres. O perfil de acertos, a célula, o custo, o impacto e o recolhimento continuam vinculados às fontes anteriores.

O [controle reprovado](../capture_south01/windup_gpu01.json) registrou 25/18 pixels de aço sobre o 2×2 sul antes do impacto. A primeira captura desta revisão mostrou o aço visível em K0/K1, mas revelou ausência do personagem quando o desenho voltava ao controlador anterior. O [arquivo da tentativa](gpu_render_failure01.zip) conserva os scripts assinados e laudos. A revisão do desenho passou a usar o mesmo comando preparado medido pela bancada para cada quadro ativo. A captura exige o registro de desenho e o compara com a pose do quadro.

## Validação

A matriz sem janela registrou 36 ações e 13.230 verificações. Os 24 golpes admitidos mantiveram a célula, o custo, o HP e o ponto da única marca, incluindo a quebra pelos upgrades. Os 12 balanços livres preservaram HP, energia e inventário. Os 96 quadros ativos de preparação e as 1.208 projeções durante as aproximações mostraram cabeça visível sem contato. O [recibo](native_ne_windup02.json) e o [arquivo nativo](native_ne_windup02.zip) comparam o K2 com os controles assinados.

Na recaptura da picareta inicial em ambos os tamanhos, os 192 PNGs passaram 2.757 verificações. Em K0 e K1, a análise encontrou 16 pixels de preenchimento metálico visíveis em cada quadro e zero sobre o cobre. A ferramenta continuou visível em K2 e o desenho foi conferido em todos os quadros ativos. As [amostras assinadas](capture01/samples01.json) e a [auditoria em janela](capture01/windup_gpu02.json) preservam essa prova. Os PNGs completos ficam no ZIP sob `test-results/e1_ne_windup02_gpu_review02`.

A cobertura em janela é da picareta inicial. Os demais materiais foram verificados sem janela e por seus atlas assinados. O piloto continua privado, sem publicação, importação ou alteração das fontes de produção.

## Reprodução

Na raiz original, execute `build_ne_windup02.py --materialize` e `audit_geometric_windup02.py` nesta pasta. O comando abaixo testa as entradas 1×1 e 2×2 e a saída 1×1, com as quatro picaretas.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/visual01/windup02'
python -B "$work/run_ne_windup02.py" --godot $godot --output test-results/ne_windup_native_novo --jobs 3
~~~

Com a janela livre, use `run_ne_windup_visual02.py --capture --godot $godot --output test-results/ne_windup_gpu_novo --material starter`. O modo `--archive-only` verifica foco, hashes, preparação e cinco quadros de ação, preservando a sequência. `--keep-originals` inclui todos os PNGs. A auditoria `audit_ne_windup_gpu02.py` mede a cor do aço visível e a interseção com o cobre nos quadros de preparação.
