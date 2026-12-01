# Bancada de fonte 02

A primeira tentativa de sintaxe detectou que o membro `reference` colidia com o método nativo de `RefCounted`. A bancada e o leitor 02 nomeiam a referência SE de `se_source`. As versões 01 e seu congelamento continuam preservados, bem como todos os PNGs e a fonte SE aprovada. O novo congelamento traz 88 caminhos.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source02.gd --output res://test-results/e1_net_e_s_vertical_source_cpu02 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/review_net_e_se_s_vertical_source02.gd --output res://test-results/e1_net_e_s_vertical_source_gpu02 --mode gpu --timeout 180
```
