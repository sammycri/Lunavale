# Impacto sul no cobre autoral 2×2

O golpe original parava 5 px antes da borda do cobre autoral. A nova pose leva a picareta e as palmas 3 px à esquerda e 4 px para baixo. O recorte dos antebraços recompõe a ligação com o corpo na pose de impacto, com cabeça, tronco e pés na posição original. Ele é escolhido para a superfície assinada quando a pose original ainda deixa um vão e a nova posição encosta na célula capturada. [Fonte e verificação das palmas](../../../../assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/receipt01.json)

A bancada repetiu por teclado as mesmas posições de pés, células e reservas dos laudos anteriores. Os quatro níveis encostaram no cobre autoral 2×2 em (589; 648), com dano, energia e recompensa iguais ao golpe anterior. O recorte apareceu aos 190 ms e permaneceu durante essa pose quando a reserva quebrou. A aproximação usa a ponte de 164 ms, e o recolhimento começa com um ajuste menor.

As 16 sessões completaram 32 gestos, incluindo o cobre 1×1, a arte de controle e a retomada por Continuar. A inicial e a lunar foram conferidas em 124 quadros em janela. O cobre 2×2 continua em ensaio. As demais posições da aproximação, os outros sentidos e a publicação da família seguem no backlog.

[Prancha do impacto e da recolha](native01/sul_cobre_autoral_2x.png) · [Recibo](native01/receipt01.json) · [Laudos e originais](native01/native_south_cuff01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/south01'
python -B "$work/run_south_cuff01.py" --godot $godot --output test-results/e1_south_cuff_authored02
python -B "$work/run_south_cuff01.py" --control-art --godot $godot --output test-results/e1_south_cuff_control02
python -B "$work/run_south_cuff01.py" --godot $godot --routes standard --materials starter --gpu --output test-results/e1_south_cuff_exact_visual01
python -B "$work/run_south_cuff01.py" --godot $godot --routes standard --materials lunar --gpu --output test-results/e1_south_cuff_exact_visual02
python -B "$work/archive_south_cuff01.py" test-results test-results/e1_south_cuff_archive_new
~~~
