# Controlador privado para rede vertical E / SE / S

O adaptador seleciona as três vistas na mesma transação nativa. E e S recebem seus polígonos de abertura desenhados. SE mantém o seletor e a abertura aprovados. A autorização do contato usa a posição corrente do inseto, sua remoção e linha de visão, com taxa e prêmios nativos, uma vez por gesto. A captura dos níveis globais 0–3 conserva a mesma arte de rede.

A bancada dirige o herói por input do jogo no bosque, após uma chegada declarada. Primeiro chega perto dos pés e espera erro sem custo, depois aproxima a boca ao mesmo inseto. Também mede quatro etapas consecutivas da descida em 30 ou 60 Hz, mudança do nível global durante a ação, pausa, reuso, recusa de chamada precoce/duplicada, retorno e restauração do progresso privado. Os polígonos dos três candidatos são confrontados com a fonte geométrica assinada. O [diff](controller_test_bridge01.diff) registra a derivação do ensaio SE validado.

A vista padrão é leste em 30 Hz. Use `--view-south` para sul, `--view-se` para o controle SE e `--rate-60` para 60 Hz. O resultado GPU deve trazer 19 capturas nativas com foco. A autoria ainda precisa da execução coordenada do Godot.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_E_SE_S_vertical_natural01.gd --output res://test-results/e1_net_E_vertical_natural_cpu01 --mode headless --timeout 160
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_E_SE_S_vertical_natural01.gd --output res://test-results/e1_net_S_vertical_natural_cpu01 --mode headless --timeout 160 -- --view-south
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_E_SE_S_vertical_natural01.gd --output res://test-results/e1_net_SE_vertical_control_cpu01 --mode headless --timeout 160 -- --view-se --rate-60
```

O leitor 02 e os 100 caminhos congelados incluem a fonte SE intacta. Este lote é privado e depende de revisão visual em situação real antes de expansão.
