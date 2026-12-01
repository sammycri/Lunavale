# Rede vertical W e SW

Cada vista usa a própria pose de cabeça, roupa, apoios e ângulo do braço. O braço dominante trabalha no plano distante e a mão cobre a pega. A contra-rotação do ombro próximo e a bota dianteira avançam na direção do golpe. O pano do mesmo aro fica acima na descida, amassa aos 160/190 ms e pende no recolhimento. As duas vistas têm nove poses ativas e repouso literal nas pontas.

[Quadros em escala de jogo](W_SW_cycle_1x01.png) · [Queda e retirada em 3×](W_SW_cycle_3x01.png) · [Geometria e fontes](source_report01.json)

O centro visível no contato fica a aproximadamente (−28,5, −1,7) px em W e (−20,1, +20,1) px em SW. O aro usa seus próprios vetores internos e nenhuma decisão do controlador. Dois desenhos manuais recuperados em 14 arquivos brutos e 20 PNGs verificados em RGBA.

A bancada carrega os lotes assinados E/SE/S e W/SW uma vez. São 55 texturas e 60 capturas nativas para revisar as cinco vistas no mesmo pivô, com amostras lógicas 30/60/144 Hz. Os PNGs e políticas das vistas já revisadas seguem preservados.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_w_sw_vertical_source01.gd --output res://test-results/e1_net_W_SW_source_cpu01 --mode headless --timeout 180
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_w_sw_vertical_source01.gd --output res://test-results/e1_net_W_SW_source_gpu01 --mode gpu --timeout 200
```

A fonte W/SW e sua abertura aguardam revisão nativa e depois ensaio no controlador privado.
