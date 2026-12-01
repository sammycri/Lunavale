# Acabamento das mangas sudeste

A prancha nativa do impacto mostrava duas faixas longas de pele. A revisão prolonga o tecido verde da própria camisa, diferencia a largura dos cotovelos e deixa os punhos expostos. A manga mais próxima recebe luz suave e uma dobra diagonal. A de trás usa a sombra da paleta original. As duas terminam com contornos em alturas diferentes. O [comparativo em 1× e 2×](sudeste_mangas_1x_2x.png) mostra a alteração nas posições capturadas de cada coluna.

| Coluna | Pele exposta no antebraço em 1×, antes → depois | Pixels alterados no recorte nativo | Contatos conferidos |
| --- | ---: | ---: | ---: |
| Direita | 76 → 19 | 83 | 8 |
| Esquerda | 74 → 17 | 83 | 8 |

Os pixels alterados se limitam à região dos dois antebraços no quadro de 190 ms. Cabeça, tronco, pernas e pés permanecem iguais. Os vetores, a escala e a rotação da picareta, as duas palmas e as outras fases usam a mesma composição. Nas 16 posições do recorte integrado, as duas palmas tiveram a mesma ligação com o corpo. Os conjuntos de pixels do aço visível e os pontos de contato coincidiram exatamente, com a borda de trabalho e a marca na célula capturada.

A revisão foi conferida em CPU. A troca de fonte no leitor e a conferência do gesto em movimento no Godot ainda precisam ser realizadas. [Manga direita](body_right.png) · [Manga esquerda](body_left.png) · [Recibo com hashes](receipt01.json)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/large02/cuffs02'
python -B "$work/build_se_cuffs02.py"
python -B "$work/preview_se_cuffs02.py"
python -B "$work/check_se_cuffs02.py" > test-results/receipt_se_cuffs02.json
~~~

A [integração no Godot](../live01/native02/receipt01.json) repetiu as duas colunas nos quatro níveis e as transações focais a 30, 60 e 144 Hz. Os 324 acertos conservaram contato, incluindo as 16 posições com manga revisada. A [prancha na mina](../live01/native02/sudeste_cobre_2x.png) mostra preparação, impacto e recolha em ambas as colunas.
