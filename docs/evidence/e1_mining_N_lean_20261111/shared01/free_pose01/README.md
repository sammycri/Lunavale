# Golpe livre ao norte com o cobre comum

Ao usar a picareta numa célula vazia, o personagem baixa as mãos e a parte alta do torso juntas no quadro K2. A pose foi derivada da inclinação norte existente. As duas palmas preservam os pixels e se deslocam 1 px nativo à esquerda e 6 px para baixo. O deslocamento se reduz em direção ao quadril e as linhas 45–63, que contêm o apoio inferior, ficam idênticas. A ferramenta conserva a geometria rígida e a perspectiva norte de cada nível, com rotação adicional de 0,07 rad só na pose livre. A captura da célula continua determinando o acerto e a versão admitida preserva a pose original.

## Prova nativa a 60 Hz

O piloto carregou o mesmo Main e a mesma história isolada do teste anterior. Em cada um dos quatro níveis de equipamento, repetiu o centro vazio, a primeira admissão e a primeira colisão no cobre 1×1 à esquerda e 2×2 pelas duas colunas. As 12 rodadas totalizaram 36 golpes principais e 9.038 verificações. Os 24 golpes admitidos conservaram as poses, contato visível, marca, força, custo de energia e HP. As 18 depleções e os nove retornos por Salvar/Continuar preservaram os resultados do controle. As 200 amostras de caminhada preservaram pés e célula, com as 24 antecipações anteriores reduzidas a zero e todos os pontos admitidos ainda fechados. O observador da pose livre tem cache próprio para evitar reutilizar a máscara da ferramenta sem rotação.

Com a picareta inicial, também percorremos as seis posições do diagnóstico e acionamos Espaço em cada uma antes de retomar a caminhada. O teste conferiu os pés exatos, aço visível em K2, vão positivo, HP 2, energia sem débito e ausência de marca. As três rodadas focais somaram 2.237 verificações, e os vãos medidos ficaram entre 1 e 5 px. A verificação das transições K1→K2 e K2→K3 manteve o sentido do arco medido e o registro do corpo em K2. Consulte as posições, vãos e laudos no [recibo nativo](native_north_free01.json).

## Busca do gesto

A [varredura da ferramenta com corpo fixo](pose_search01.json) reproduziu os seis pré-toques em 47 posições únicas do controle. Seis rotações e translações dentro da tolerância de 2 px das palmas separaram o metal da pedra em todas as posições vazias. A melhor deixava 9–12 pixels do metal visíveis, frente aos 36–39 originais. Essa postura foi descartada. A [busca com mãos e torso baixados juntos](posture_search01.json) mediu 3.296 poses válidas com os pés plantados. A escolhida separou as 23 posições vazias e conservou 36–46 pixels de aço visíveis na projeção inicial.

O resultado cobre as rotas assinadas do cobre comum e os quatro níveis de equipamento. O ciclo contínuo em janela e outros minérios e acessos ainda precisam de revisão. A candidata permanece privada.

## Reprodução

Na raiz do projeto, gere a pose, confira os hashes e copie as duas fontes novas para `tests/`, removendo só `.txt`. A cópia assinada de `review_main_mining_north_shared01.gd` vem da pasta acima. As dependências de base permanecem as da [bancada norte anterior](../README.md).

~~~powershell
$work = 'docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01'
python -B "$work/scan_north_free01.py"
python -B "$work/scan_north_posture01.py"
python -B "$work/prepare_north_free01.py"
python -B "$work/run_north_free01.py" --godot $godot --output test-results/e1_north_free_matrix02 --jobs 2
python -B "$work/archive_north_free01.py" test-results/e1_north_free_matrix02 --output-prefix test-results/e1_north_free_matrix02/native_north_free02
~~~

O [manifesto de fontes](sources01.json) prende o Main, as três fontes privadas e o PNG. O [arquivo de evidência](native_north_free01.zip) reúne os relatórios das 15 rodadas, logs e saves isolados.
