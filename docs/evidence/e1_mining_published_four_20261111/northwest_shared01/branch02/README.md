# BL-011.05 — inclinação diagonal da picareta inicial no noroeste

A revisão diagonal reduz a subida máxima de 8 para 5 px. O tronco e as mãos se inclinam junto com a ferramenta em direção à pedra. No maior avanço, o conjunto se move 5 px para a esquerda e 5 px para cima, com a ferramenta rígida girada 16° ao redor da pega primária. A pedra 1×1 usa amplitude menor. O acerto usa a reserva já admitida e a altura local da mira. O gesto livre mantém a projeção recolhida da revisão anterior. O encaixe preserva sete linhas inferiores do corpo e mantém a duração e a sequência de quadros. [Revisão vertical](../branch01/README.md) · [Comparação estática em CPU](nw_k2_cpu_comparison01.png)

A matriz nativa passou 17.212 verificações em 614 posições, 36 gestos reais e 1.008 quadros. Todos os 142 estados admitidos fecharam contato e os 472 estados de gesto livre ficaram separados da pedra. Os 18 acertos geraram uma marca cada e os 18 balanços livres ficaram sem dano, custo ou marca. Células, pés, reservas e colisões coincidiram com os registros anteriores. Os dois vãos da faixa −7 px fecham no contato real por Espaço, com uma marca, 1 HP e custo de 4 em cada golpe. No 1×1 a mudança foi de 4,47 para 0 px e no 2×2, de 7,28 para 0 px. A cabeça usa o mesmo ângulo nos comandos do desenho e na medição do efeito. [Recibo nativo](native_northwest_branch02.json) · [Laudos completos](native_northwest_branch02.zip)

A comparação estática mostra menos alongamento que o piloto vertical. A conferência em janela deve verificar o ritmo do gesto, a transição entre K1 e K2 e a silhueta da picareta nas posições extremas. A prova é privada, sem expansão a outros materiais, dispositivos, vistas ou catálogos de minério.

## Reprodução

Execute na pasta original com as texturas já importadas. A variável $godot aponta para o executável de console. Use um diretório de saída novo.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02'
python -B "$work/prepare_branch02.py"
python -B "$work/run_branch02.py" --godot $godot --output test-results/e1_northwest_diagonal_replay01
python -B "$work/compare_pose02.py"
~~~
