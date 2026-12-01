# BL-011.05 — alinhamento focal da picareta inicial no noroeste

O piloto gira a picareta 4° e eleva sua origem em 1 px durante o quadro de impacto K2 quando a mira já está nos 2 px internos da borda leste da célula e entre 20 e 24 px de altura local. O ajuste usa a mira existente da grade de 32 px. A arte da picareta, o corpo com as mãos e solas, a seleção, a física das pedras, os quatro quadros vizinhos e o relógio do gesto foram preservados. As duas mãos ficam dentro da tolerância nativa, com erros máximos de 1,692 e 1,271 px nas posições verificadas. [Contraprova inicial](../README.md) · [Controlador privado](review_main_mining_northwest_alignment01.gd.txt)

| Verificação | Resultado |
| --- | --- |
| 203 posições em seis aproximações por entrada real | Mesmas posições dos pés, células, reservas, admissões e colisões. As 46 admissões fecharam o contato. Os 15 pré-toques existentes ocorreram nas mesmas posições. |
| 12 gestos com Espaço | Seis acertos com 1 HP, 4 de energia e uma marca. Seis golpes vazios gratuitos. O golpe crítico 2×2 anterior passou de 2 px de vão para contato e marca. |
| 411 posições adicionais com linhas deslocadas 2 px | Nove vãos já presentes em duas aproximações da linha −7 px. O piloto não introduziu novos vãos ou pré-toques. Os mesmos 29 pré-toques desse recorte persistem. |
| Seis gestos extras nas posições medidas das linhas −2, −7 e +3 px | Os dois golpes da linha −7 tiraram 1 HP e custaram 4 com vãos de 4,47 px na 1×1 e 7,28 px na 2×2, sem marca. Os outros quatro gestos foram vazios. |

As primeiras seis rodadas somam 4.472 verificações técnicas. Na busca de transformação, 29 rotações sem translação conservaram o vão original sempre que a empunhadura era válida. Entre 77 combinações medidas, quatro fecharam esse vão e uma preservou ambas as mãos em todas as 203 posições. Cinco pré-toques persistem com qualquer translação inteira até 3 px em cada eixo. [Laudo focal](native_northwest_alignment01.json) · [Laudo das linhas vizinhas](native_northwest_alignment_probes01.json)

As sondas mantêm o noroeste aberto. A próxima tentativa deve rever como a mira cruza a borda da célula durante a aproximação oblíqua, conservando a escolha de uma célula inteira e evitando deslocar o cabo para fora das mãos. O ajuste focal ficou em bancada privada com Main fixado em 74167b3a. A matriz cobre apenas a picareta inicial e o cobre comum 1×1 e 2×2, por entrada de teclado a 60 Hz e sem janela.

## Reprodução

Execute na pasta original com as texturas da bancada já importadas. A variável $godot aponta para o executável de console. Os modelos em texto materializam somente cenas privadas em tests. Use diretórios de resultado ainda inexistentes.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01/alignment01'
python -B "$work/prepare_alignment01.py"
$env:LUNAVALE_MINING_REVIEW_VIEW = 'up_left'
foreach ($scope in @('sweep','critical','gestures')) {
    $env:LUNAVALE_MINING_REVIEW_NW_SCOPE = if ($scope -eq 'critical') { 'sweep' } else { $scope }
    $script = if ($scope -eq 'critical') { 'test_mining_northwest_alignment_critical01.gd' } else { 'test_mining_northwest_alignment01.gd' }
    foreach ($size in @('1x1','2x2')) {
        $env:LUNAVALE_MINING_REVIEW_FOOTPRINT = $size
        python -B tools/run_scoped_candidate.py --godot $godot --script "res://tests/$script" --output "res://test-results/e1_northwest_alignment_replay01/${scope}_$size" --mode headless --timeout 160 -- --only-60
    }
}
~~~

Para reconstruir as sondas, execute prepare_probes01.py, selecione o escopo sweep e use os testes mask, angle e combined para cada reserva. O teste dense usa o mesmo escopo com LUNAVALE_MINING_NW_DENSE_OFFSET em −2 e +2. O preparador prepare_dense_strike01.py aceita a pasta desses resultados e fixa as seis posições para test_mining_northwest_alignment_dense_strike01.gd. Os ZIPs incluem relatórios de execução e hashes das fontes. [Rodadas focais](native_northwest_alignment01.zip) · [Sondas e golpes vizinhos](native_northwest_alignment_probes01.zip)
