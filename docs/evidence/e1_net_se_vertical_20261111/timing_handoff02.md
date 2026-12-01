# Descida SE ajustada para 30 e 60 Hz

O sucessor muda somente as duas transições visuais de 75 para 65 ms e de 105 para 99 ms. As poses, camadas, pivô, alcance, abertura, contato 160 ms e lógica nativa do piloto 01 são idênticos. A hipótese é mostrar quatro instantes distintos da descida em 30 Hz e distribuir melhor os passos a 60 Hz.

A [comparação das chaves](timing_comparison02.json) prevê reduzir o maior deslocamento da boca durante a descida a 30 Hz de 23 para 13 pixels da fonte, e o maior salto do ciclo de 23 para 19,92. A 60 Hz o deslocamento máximo da descida fica em 13 pixels da fonte e seus intervalos observados passam de aproximadamente 33/17/33 a 33/33/33 ms. A preparação de 40 ms fica entre amostras a 30 Hz. Os números acima ainda vêm da projeção da fonte.

A bancada de controlador conserva a história privada, as quatro verificações de nível, a pausa e o percurso real de aproximação do piloto 01. A cadência padrão é 30 Hz, com tolerância de navegação proporcional ao passo real. A opção `--rate-60` mantém o passo anterior. A bancada mede a ponta renderizada na queda, os quatro estados consecutivos e seu intervalo efetivo no controlador. O [diff de derivação](controller_test_bridge02.diff) registra a diferença exata da bancada.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_SE_vertical_natural02.gd --output res://test-results/e1_net_SE_vertical_natural_cpu02_30 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_SE_vertical_natural02.gd --output res://test-results/e1_net_SE_vertical_natural_gpu02_30 --mode gpu --timeout 180
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_SE_vertical_natural02.gd --output res://test-results/e1_net_SE_vertical_natural_cpu02_60 --mode headless --timeout 160 -- --rate-60
```

A execução e a comparação nativa ainda precisam ser verificadas. Candidato privado e sem novas vistas.
