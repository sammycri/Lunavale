# Rede SE com descida vertical

O piloto anterior confundia o movimento com uma varrida lateral. A mão ficava praticamente na mesma altura enquanto a ponta descrevia um arco largo. No contato SE, a distância mão–centro do aro era 46,35 px, próxima da altura visível do herói.

O candidato foi desenhado a partir de uma ação de baixar a boca da rede sobre o inseto, como se a estaca de referência subisse pela abertura. A mão acompanha a queda, com flexão dos joelhos e deslocamento curto do quadril para a frente. O pé traseiro fica plantado de 40 a 224 ms e o da frente de 105 a 224 ms. A malha fica acima do aro no trecho de captura, com tecido e aro reduzidos e cabo terminando junto à palma. A variação de projeção é desenhada em cada pose, com altura constante do herói e equipamento articulado por uma única pega. Em 75, 105, 132 e 160 ms, os centros do aro têm x = 65 e y = 33, 45, 56 e 69 em coordenadas nativas do rig. A fase em 190 ms sustenta o fecho antes do recolhimento. A coluna está somente na prancha de diagnóstico.

A comparação [em 1×](before_after_1x01.png) e [em 3×](before_after_3x01.png) usa o registro nativo anterior em cima e o candidato composto a partir das camadas Workbench embaixo, com o mesmo pivô de pés e a altura 47. A [descida em 4×](source_drop_4x01.png) e o [corpo isolado em 3×](source_body_3x01.png) permitem revisar o gesto. A boca tem eixos projetados de aproximadamente 15 × 8 px. A distância mão–centro no contato é 23,15 px. A leitura de rede flexível versus cesta em tamanho real continua em revisão.

Dois desenhos manuais concluídos no PixelLab Workbench, com 9 poses ativas próprias do corpo e 9 projeções rígidas da rede. A primeira tentativa foi rejeitada antes da renderização por aceitar apenas tempos em múltiplos de 10 ms. As receitas 02 ajustam somente a temporização de inspeção e os nomes das camadas corporais no Workbench. O relógio da bancada usa os tempos propostos de 0/16/40/75/105/132/160/190/224/268/310 ms e os valores do jogo de movimento 320 ms, contato 160 ms e reuso 360 ms. Os PNGs exportados são literais dos arquivos NPZ, conferidos em RGBA, com repouso canônico literal nas duas pontas. Os oito arquivos originais e suas somas estão no [recibo](download_receipt01.json).

A [fonte privada](../../../assets/art/action_v6/net_se_vertical01/private01/fixture01.json) inclui o polígono candidato da abertura a 160 ms, derivado dos vetores do aro interno e transladado pelo socket da pega. O alfa é usado para conferência de fonte, sem autoridade para captura. O adaptador privado de captura e o ensaio de aproximação serão avaliados depois da revisão da bancada. O escopo contém uma rede visual só e apenas a vista SE.

## Validação da fonte

Execute pelo encaminhador privado já usado no projeto. Para lógica, use modo headless. Para raster nativo, use modo gpu. A saída deve ser inédita em cada execução.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_se_vertical_source01.gd --output res://test-results/e1_net_SE_vertical_source_cpu01 --mode headless --timeout 120
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_se_vertical_source01.gd --output res://test-results/e1_net_SE_vertical_source_gpu01 --mode gpu --timeout 120
```

A bancada verifica o cache finito, encaixe da palma e centro, coluna de queda, tempos antes/no/depois das fronteiras em 30/60/144 Hz e os arquivos protegidos antes/depois. No modo GPU produz 12 PNGs em tamanho nativo, incluindo o repouso de controle, e exige foco contínuo. A autoria não executou a bancada no Godot. Sem aceite de captura real, de família ou de publicação.
