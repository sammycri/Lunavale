# W e SW no controlador privado

O mesmo adaptador do bosque passa a selecionar W e SW. As aberturas próprias partem dos vetores internos de seus aros e a transação permanece a mesma. Os gestos no vazio e a reação quando a boca passa pelo inseto continuam dependentes da posição corrente, da linha de visão e do mesmo custo de captura. E/SE/S mantêm a fonte e os polígonos anteriores.

O ensaio usa W a 30 Hz por padrão. `--view-southwest` seleciona SW, `--rate-60` seleciona a outra cadência. As opções `--view-east`, `--view-southeast` e `--view-south` exercitam controles. O [congelamento](controller_freeze01.json) verifica 200 caminhos e preserva o registro das fontes aceitas. Aguarda execução coordenada no motor.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_W_SW_vertical_natural01.gd --output res://test-results/e1_net_W_natural_cpu01 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_W_SW_vertical_natural01.gd --output res://test-results/e1_net_SW_natural_cpu01 --mode headless --timeout 160 -- --view-southwest
```

Para revisão em cena, rode novamente com modo gpu, timeout 180 e saída nova. O ensaio é privado, incluindo as regras de captura.
