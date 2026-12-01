# Exportação das poses de mineração a oeste

O arquivo [west_variants01.json](../../../../../../../../assets/art/action_v6/mining_frame_family_candidate01/west/west_variants01.json) contém os cinco quadros em 0, 100, 140, 180 e 400 ms de cada um dos quatro níveis. O ciclo dura 475 ms. Os ramos livre e admitido compartilham os mesmos comandos-base. K2 traz o corpo plantado, as duas partes do recorte da picareta e as palmas. Os comandos preservam origem relativa, profundidade, rotação, recorte e escala. O índice contém os hashes dos arquivos e dos pixels de dez texturas. Cada nível tem a sua definição assinada de metal.

## Ordem de composição

1. Reconstrua a pose-base pelo pé capturado e arredonde as origens. K0, K1, K3 e K4 terminam aqui.
2. Em K2, use a coluna da célula alcançada e congelada pelo seletor. Compare com a coluna da borda já desenhada. Se diferirem em uma coluna e um pixel horizontal alinhar a borda, mova as duas partes da picareta, as palmas e a borda juntas. O corpo plantado conserva sua origem. A correção de grade também se aplica ao gesto livre.
3. Só no ramo admitido, com uma reserva de cobre 2×2 da variante e fonte exatas em `recipe.follow`, avalie a testemunha assinada do K2 resultante. Se a pose-base já tocar, conserve-a. Se a recusa for a ausência de contato, ensaie um pixel para oeste nos mesmos comandos. Use o ensaio apenas se ele gerar uma testemunha válida. Use a geometria da reserva capturada durante todo K2, inclusive após o golpe esgotá-la.

O seletor e a transação já operam sobre a célula inteira. Os ajustes de composição conservam a célula, o pé, a colisão, a cobrança e o dano. O material substitui a textura e a máscara, com a mesma geometria no contato.

## Contraprovas

O [recibo](report01.json) compara 180 reconstruções dos quadros-base, 528 pontos de fronteira da correção de grade e 186 contextos com o controlador anterior. A posição arquivada (1010,9016, 367,1067) exigiu o pixel extra nos quatro níveis. O gesto livre na mesma posição, a pedra 1×1, o ferro 2×2, o cobre de outra variante e o controle que já tocava preservaram a pose.

Na malha da rocha assinada, 42 posições corrigiram um vão e 30 posições dentro da caixa dessas correções dispensaram o ajuste. Na mesma célula (30,11) e em Y 357,125, X 1010,625 ganhou contato e X 1010,9016 permaneceu sem contato. Em X 1010,125, Y 359,125 ganhou contato e Y 361,125 já tocava. Uma faixa horizontal, uma vertical ou uma caixa única conflitaria com essas observações. A testemunha da forma preserva a precedência entre contato existente, vão corrigível e vão que continua aberto.

## Reprodução

Execute na pasta original com `$godot` apontando para o Godot de console.

~~~powershell
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/export_mining_pose_west01.gd --mode headless --timeout 120 --output res://test-results/e1_mining_west_pose_export_repro
~~~

O exportador reutiliza a composição do exportador norte/leste e confronta a reconstrução com o controlador oeste. A saída contém a tabela, o recibo com os pinos e os logs. A prova foi feita sem janela e cobre a extração dos dados. A integração com o leitor permanece uma etapa separada.
