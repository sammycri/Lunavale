# Rede vertical vista de costas

N, NE e NW têm nove poses ativas próprias, repousos canônicos e projeções de aro desenhadas para cada direção. N conserva o registro (0,2) e os três quadros N02 aprovados, em 30 comparações literais de camadas RGBA. A mão baixa à altura do ombro. A nuca encobre parte do aro no contato. A mão, parte direita da abertura e cabo continuam legíveis. NE inclina o corpo à direita e NW mantém a mão dominante no plano distante. As duas diagonais miram aproximadamente a (±25,2, −24,3) px dos pés.

[Prancha completa em 1×](rear_cycle_1x01.png) · [Descida e recolhimento em 3×](rear_cycle_3x01.png) · [Geometria e fontes](source_report01.json)

Dois desenhos manuais entregaram 20 arquivos brutos e 30 PNGs literais. A primeira submissão do corpo passou do limite de bytes do Workbench antes de renderizar. O envio 02 compacta apenas espaços, mantendo o mesmo JSON. Os cinco lados aprovados usam os mesmos atlas e relógio no leitor das oito vistas.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_vertical_family_source01.gd --output res://test-results/e1_net_vertical_family_source_cpu01 --mode headless --timeout 180
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_vertical_family_source01.gd --output res://test-results/e1_net_vertical_family_source_gpu01 --mode gpu --timeout 220
```

A bancada verifica os oito repousos, 88 fontes e 96 imagens nativas, com amostras lógicas em 30/60/144 Hz. A fonte tem 272 caminhos congelados. A revisão no motor e as rotas do controlador ainda precisam passar.
