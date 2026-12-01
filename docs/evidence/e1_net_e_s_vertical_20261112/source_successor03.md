# Bancada de fonte e controlador 03

A tentativa 02 corrigiu a colisão com o método `RefCounted.reference()`. O parser então encontrou a chamada do desenhista sem a cor exigida. O leitor 03 encaminha a cor e usa branco como valor padrão. Os PNGs, rig, polígono, tempos e assinaturas anteriores continuam preservados.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source03.gd --output res://test-results/e1_net_e_s_vertical_source_cpu03 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source03.gd --output res://test-results/e1_net_e_s_vertical_source_gpu03 --mode gpu --timeout 180
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_E_SE_S_vertical_natural03.gd --output res://test-results/e1_net_E_vertical_natural_cpu03 --mode headless --timeout 160
```

O ensaio de controlador continua usando as opções `--view-south`, `--view-se` e `--rate-60`. O [handoff do controlador](controller_handoff01.md) descreve os casos e o escopo.
