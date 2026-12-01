# Oito vistas da rede no controlador privado

Cada vista seleciona um gesto, um aro e o polígono interno da mesma rede. O contato continua aos 160 ms e a resolução considera uma vez a posição corrente do inseto, a linha de visão e a remoção. A transação e o custo do jogo são reutilizados. O nível global 0–3 é capturado no início e conserva a mesma arte. O registro de N desloca corpo, rede e abertura uma vez no mesmo sistema de coordenadas.

A bancada usa N a 30 Hz por padrão. Em N, prova também que um inseto de raio 3 px no eixo norte exato toca a abertura parcialmente oculta. O caso `--north-axis` usa input no bosque para aproximar o inseto real do eixo dos pés e registra o erro horizontal observado. As rotas convencionais posicionam o inseto visivelmente sob a boca. As oito vistas continuam privadas.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_vertical_family_natural01.gd --output res://test-results/e1_net_N_natural_cpu01 --mode headless --timeout 180
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_vertical_family_natural01.gd --output res://test-results/e1_net_NE_natural_cpu01 --mode headless --timeout 180 -- --view-northeast
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_vertical_family_natural01.gd --output res://test-results/e1_net_NW_natural_cpu01 --mode headless --timeout 180 -- --view-northwest
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_vertical_family_natural01.gd --output res://test-results/e1_net_N_axis_cpu01 --mode headless --timeout 180 -- --north-axis --rate-60
```

`--view-east`, `--view-southeast`, `--view-south`, `--view-southwest` e `--view-west` selecionam os controles anteriores. Para capturas, repita com saída nova e modo gpu. O congelamento inclui 295 caminhos e os mesmos atlas dos cinco controles. A execução no motor é coordenada à parte.
