# BL-011.05 — noroeste com projeções separadas para acerto e gesto livre

O controlador privado mantém a seleção inteira e guarda uma escolha de apresentação depois que Espaço inicia a ação. A prévia de mineração existente informa a reserva já admitida. O acerto mantém a rotação original e inclina a parte superior junto com as mãos e a picareta até 8 px para cima, de acordo com a altura local na célula e o tamanho da reserva. O gesto livre recolhe a parte superior 5 px e gira a picareta rígida até 10° enquanto a mão ativa continua na pega. A inclinação começa em 100 ms, atinge o máximo em 140 ms, passa pelo impacto e retorna até 246 ms. As quatro linhas de apoio inferiores continuam iguais às do corpo publicado. [Contraprovas de origem](../alignment01/README.md)

| Prova | Resultado |
| --- | --- |
| Caminhada em 18 trajetórias das duas reservas | 614 posições de entrada. As 142 admissões tocaram com aço visível e os 472 gestos livres projetados ficaram separados da pedra. A célula, a reserva, os pés e a colisão coincidiram com os registros anteriores. |
| Golpes reais por Espaço nas mesmas trajetórias | 18 acertos com uma marca, 1 HP e custo de 4. Outros 18 gestos livres completaram as cinco poses sem dano, custo ou marca. |
| Primeiras admissões na faixa −7 px | Na pedra 1×1, o vão de 4,47 px fechou na mesma célula (31, 5). Na 2×2, o vão de 7,28 px fechou na mesma célula (30, 12). |
| Conferência nativa dos quadros | 1.008 quadros e 17.212 verificações. Os comandos do desenho e da medição coincidiram em K2. A maior diferença na pega primária foi 1,207 px e, na secundária ativa, 1,001 px. |

O ensaio inicial dos golpes foi refeito porque a bancada aplicava a tolerância da segunda mão também aos quadros de uma mão. O novo teste aplica a mesma regra do renderer e confere todas as poses. A composição raster estática revelou alongamento perceptível das pernas no deslocamento vertical extremo da pedra 2×2, embora os pixels das solas estejam preservados. A aprovação artística e a captura gráfica continuam abertas. O escopo nativo cobre a picareta inicial, o cobre comum 1×1/2×2, teclado a 60 Hz e as rotas medidas. O Main, o projeto e as duas imagens de minério permaneceram idênticos. [Recibo nativo](native_northwest_branch01.json) · [Laudos completos](native_northwest_branch01.zip)

## Reprodução

Execute na pasta original com as texturas já importadas. A variável $godot aponta para o executável de console. O preparador materializa somente scripts privados em tests.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch01'
python -B "$work/fit_poses01.py"
python -B "$work/prepare_branch01.py"
python -B "$work/run_branch01.py" --godot $godot --output test-results/e1_northwest_branch_replay01
~~~
