# Ciclo SE com mira diagonal

A nova fonte completa a amostra anterior com seis transições e os dois repousos canônicos. As três poses revisadas de 65, 132 e 160 ms são idênticas em RGBA, comprovadas em 27 comparações de camadas do corpo e 3 da rede. O [ciclo em 1×](cycle_SE_axis_1x01.png) e [3×](cycle_SE_axis_3x01.png) mostra o deslocamento da mão e a flexão do corpo. A boca desce em x = 56 com y = 48, 60, 72 e 84. As duas solas se mantêm de 99 a 224 ms. O pano comprime em 160/190 e pende na retirada de 224/268. Os centros da palma, pega, ombro, cotovelo e punho foram verificados nos pixels fonte. [Relatório](source_report01.json)

A fonte e a abertura SE anteriores estão assinadas e preservadas. E e S usam os mesmos assets e dados no novo adaptador privado. A abertura SE candidata deriva dos vetores internos da nova arte e mira (+20,14, +20,14) px dos pés. O jogo normal continua independente. A nova composição precisa de avaliação nativa e do mesmo ensaio no bosque.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source04.gd --output res://test-results/e1_net_se_axis_source_cpu01 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source04.gd --output res://test-results/e1_net_se_axis_source_gpu01 --mode gpu --timeout 180
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_E_SE_S_vertical_natural04.gd --output res://test-results/e1_net_se_axis_Main_cpu01 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_E_SE_S_vertical_natural04.gd --output res://test-results/e1_net_se_axis_Main_gpu01 --mode gpu --timeout 180
```

A bancada de controlador inicia em SE a 30 Hz. `--rate-60` seleciona 60 Hz, `--view-east` e `--view-south` selecionam os controles. O congelamento de fonte verifica 127 arquivos e o de controlador, 138. A autoria ainda não executou Godot nem publicou esta vista.
