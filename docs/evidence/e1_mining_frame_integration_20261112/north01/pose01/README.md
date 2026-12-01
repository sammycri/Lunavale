# Alcance da picareta ao norte

A varredura na cópia isolada percorreu as mesmas 960 posições com teclado. Os 32 acertos que tinham vão passaram a marcar na célula capturada. Os 688 acertos que já encostavam mantiveram os mesmos quadros, aço visível e marca. Os 240 gestos livres também conservaram os quadros registrados. A correção só foi selecionada nos quatro pontos do laudo, repetidos nos quatro níveis e nas duas artes.

| Reserva | Ajuste no contato de 140 ms | Aço visível | Erro máximo de alinhamento das palmas em K2 |
| --- | --- | ---: | ---: |
| 1×1 | Ferramenta 1 px para baixo, com o corpo da pose original | 33–36 px | 1,474 px |
| 2×2 | Ferramenta 2 px à direita e 2 px para cima, com torso e mãos acompanhando | 40–43 px | 0,889 px |

No 1×1, o menor ajuste medido fechou os dois vãos com as duas palmas sobre o cabo. A âncora antiga de desenho cai fora da célula nos dois pontos e segue válida para desempatar a marca. A testemunha do aço fica dentro da célula. O texel (123, 56) do atlas K2, visível e metálico nos quatro níveis, oferece uma âncora opcional dentro da célula para uma revisão futura. O piloto manteve a âncora antiga.

No 2×2, a preparação anterior desenhava a picareta sobre a pedra antes de 140 ms. A candidata usa as poses curtas já assinadas e desloca ferramenta e torso nos dois quadros. Em K0, a ferramenta recua em (−1, +3) px. Em K1, recua em (−2, +2) px. As duas mantêm aço ou cabo visível, mão ligada e abertura até a rocha. No impacto, o corpo acompanha o alcance. Os recortes preservam os pixels das palmas nas novas posições e todo o apoio a partir da linha nativa 45. K3 e K4 conservam o desenho original. [Comparativo em 1× e 2×](norte_1x_2x.png) · [Pinos, máscaras e pegas](receipt01.json)

## Entrada real no Godot

No cobre autoral, 48 golpes transacionais repetiram os dois pontos por reserva, os quatro níveis e 30, 60 e 144 Hz. Cada golpe debitou 4 de energia, aplicou um único dano e produziu a mesma marca dentro da célula nos três relógios. Os níveis que quebraram a reserva deram a recompensa esperada. O ensaio examinou os quadros anteriores a 140 ms no relógio real e confirmou abertura até a rocha. [Recibo nativo](native_receipt01.json)

## Integração

Carregar os três recortes de 64×64 assinados e associá-los apenas à pose admitida norte que precisa de alcance extra. Confirmar a superfície de cobre pelo ID, caminho e assinatura e manter o resultado do seletor. Se o golpe original já deixa marca, conservar a composição. Se a recusa decorre de vão, testar o alcance por tamanho. A testemunha do aço visível precisa cair na célula capturada e a preparação precisa ficar livre de contato. Congelar a escolha para o golpe atual. O código do piloto está nos fragmentos `north_trial01.gd.txt` e `family_north_trial01.gd.txt`.

O ensaio usou uma cópia isolada do estado `83ff4a74`. Os três PNGs ficaram na pasta de arte dessa cópia e foram verificados pela guarda de bytes e de pixels. A bancada usou leitura de textura em memória. A importação e a avaliação gráfica da integração aparecem abaixo.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/north01/pose01'
python -B "$work/build_north_pose01.py" > test-results/receipt_north_pose_repro.json
python -B "$work/preview_north_pose01.py"
python -B "$work/run_north_trial01.py" --godot $godot --project $project --output "$project/test-results/north_full_repro" --mode both
python -B "$work/run_north_trial01.py" --godot $godot --project $project --output "$project/test-results/north_control_repro" --mode sweep --variant control_1x1 control_2x2
python -B "$work/archive_north_trial01.py" "$project/test-results/north_full_repro" "$project/test-results/north_control_repro" --receipt test-results/receipt_north_native_repro.json --archive test-results/north_native_repro.zip
~~~

A cópia precisa das fontes geradas `main_mining_north_scan_*` e `test_mining_north_scan_*`, do cache de texturas do projeto e de uma pasta `assets/art` que permita preparar o recorte localmente. O caminho original do ZIP integral era `test-results/e1_north_trial01_raw.zip`.

## Integração no controlador conjunto

As três fontes foram importadas pelo Godot e verificadas pelos hashes de arquivo e pixels. O cobre 2×2 reutiliza a preparação curta já assinada, com torso e mãos acompanhando a ferramenta. A preparação antiga do golpe admitido foi recusada na primeira tentativa por tocar a rocha cedo. O candidato usa a preparação curta só nas posturas em que a marca do impacto e a separação antes dele foram confirmadas.

A repetição por teclado confirmou contato nos 720 acertos, preservando 688 marcas anteriores e 240 gestos livres. A inicial e a lunar repetiram as transações focais a 30, 60 e 144 Hz. As capturas de 62 quadros com a inicial mostram os dois tamanhos na cena da mina. [Recibo integrado](native01/receipt01.json) · [Prévia 2×](native01/norte_alcances_2x.png) · [Pacote da cópia isolada](isolated01.zip)
