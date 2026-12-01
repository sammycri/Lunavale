# BL-011.05 — matriz da pose intermediária sul

A matriz do controlador conjunto reuniu 24 grupos com as picaretas inicial, cobre, ferro e lunar, pedras 1×1 e 2×2 e deslocamentos laterais de −4, 0 e +4 px. Cada grupo repetiu um gesto livre, um primeiro acerto admitido e um acerto junto à colisão a 30, 60 e 144 Hz. Três grupos reaproveitaram os resultados focais assinados da mesma fonte. [Pose e captura focal](../README.md)

| Medida | Resultado |
| --- | --- |
| Gestos reais | 216, com 72 em cada frequência |
| Acertos e gestos livres | 144 acertos com uma marca, 72 gestos livres sem custo ou efeito |
| Quebras | 108, com a recompensa do controlador anterior |
| Pose intermediária | 504 quadros, todos antes do impacto de 190 ms e sem testemunha antecipada de contato |
| Pegas | Erros máximos de 0,690 px na primária e 0,704 px na secundária |
| Verificações nativas | 45.612, todas aprovadas |

Cada posição de aproximação, célula, pé, K2, ponto de efeito, dano, custo, ocupação e recompensa foi pareada ao arquivo assinado do controlador conjunto anterior. O laudo gráfico existente cobre a picareta inicial contra a pedra 2×2 na faixa −4. A ampliação ocorreu sem janela. O piloto continua privado. [Recibo](native_south_bridge_matrix01.json) · [Camada combinável](../combined01/README.md)

## Reprodução

A partir da pasta original, use o Godot de console em $godot e um diretório de saída novo. Passe --fresh para repetir inclusive os três focais.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/south_bridge01/matrix01'
python -B "$work/run_south_bridge_matrix01.py" --godot $godot --output test-results/e1_south_bridge_matrix_replay01 --jobs 4 --fresh
python -B "$work/archive_south_bridge_matrix01.py" test-results/e1_south_bridge_matrix_replay01
~~~

O ZIP integral da rodada está em test-results/e1_south_bridge_matrix01/native_south_bridge_matrix01.zip.
