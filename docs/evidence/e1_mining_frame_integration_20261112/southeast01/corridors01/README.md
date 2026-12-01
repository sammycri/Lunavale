# BL-007.08 — corredores sudeste em quatro superfícies 1×1

A correção privada fecha os 84 vãos de impacto do sudeste na matriz combinada. Cada mudança exige um golpe já admitido na mesma célula e um vão na pose original. As quatro superfícies 1×1 são reconhecidas por ID, caminho e assinatura dos pixels. As palmas e a ferramenta se deslocam juntas. A moldura do corpo mantém a mesma posição e o relógio conserva o contato de 190 ms.

| Material | Contatos preservados | Vãos fechados | Contatos finais |
| --- | ---: | ---: | ---: |
| Pedra | 156 | 20 | 176 |
| Cobre | 164 | 12 | 176 |
| Ferro | 152 | 24 | 176 |
| Cristal | 148 | 28 | 176 |

A matriz repete 48 caminhadas locais do conjunto combinado, em três faixas e quatro níveis, com a mesma seleção, passos, posição, visada e limite de colisão. O teste compara os quadros preparados após pressionar Space e cancela essas amostras antes de consumir energia. Os 620 contatos anteriores mantêm os mesmos pontos, células e resultados ópticos.

## Preparação e empunhadura

Na primeira chegada da faixa central de cada um dos depósitos de cobre, ferro e cristal, deslocar a ferramenta em (+4,+1) com o corpo original deixava a palma menor de seis pixels sem sobreposição com a manga. A candidata usa (+3,+3) em K2 e o recorte esquerdo já assinado. O recorte conserva a posição do corpo e conecta ambas as palmas. O braço faz meia extensão em K1 e volta pelo alcance (+2,+2) em K3.

Os três últimos passos da faixa +7 de pedra e ferro exigiram afastar a picareta no preparo para que ela chegasse ao minério só no impacto. K1 usa (0,−1), (−4,−3) e (−6,−4). Os vetores correspondentes em K2 são (0,−2), (−2,−3) e (−3,−5). Esses ajustes só são escolhidos para as assinaturas 1×1 de pedra e ferro e quando a pose original não toca.

A auditoria raster examinou 872 estados distintos das 84 correções, tomando amostras a cada 0,5 ms entre 80 e 310 ms e nos instantes de 30, 60 e 144 Hz. Nenhum equipamento apareceu sobre o minério antes de 190 ms. Cada componente visível das palmas manteve pelo menos dois pixels em comum com o corpo. Nenhuma posição dessa matriz exige um recorte novo. O ensaio mede contato e ligação no raster e segue sem revisão de fluidez em janela.

## Golpes concluídos

Quatro replays por teclado caminharam até o depósito e completaram Space a 30, 60 ou 144 Hz. Cada golpe afetou a célula indicada uma vez, cobrou 4 de energia e emitiu a marca no ponto previsto. A recompensa foi aplicada somente quando o depósito quebrou.

Oito replays assinados do cobre 2×2 cobriram as duas colunas e os quatro níveis. Os 1.080 registros, incluindo a repetição por coluna, e as oito transações nativas coincidem integralmente com o lote anterior. Nesse conjunto, 648 registros são golpes admitidos.

## Integração e reprodução

O [módulo privado](candidate04.gd.txt) substitui apenas o leitor sudeste da cópia. No leitor de família, acrescente `_southeast_small_preparation` como Vector2, preencha-o após `Southeast.choose` com `Southeast.small_preparation(geometry,_southeast_follow)` e envie-o como quarto argumento de `Southeast.shift_at`. O executor faz essa ligação no controlador combinado privado. A cena e os scripts compartilhados seguem intactos.

Com uma cópia independente sob `test-results`, o Godot de console em `$godot` e as texturas já importadas, execute a partir da raiz.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01'
python -B "$work/run_se_corridor01.py" --project $copia --godot $godot --output southeast-dense02 --candidate "$work/candidate04.gd.txt"
python -B "$work/run_se_paid01.py" --project $copia --godot $godot --from-run southeast-dense02 --output southeast-paid03
Push-Location -LiteralPath $copia
$large = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/large02'
python -B "$large/run_native_large_cuffs01.py" --face left --godot $godot --materials starter copper iron lunar --output test-results/southeast-corridor-large-left02
python -B "$large/run_native_large_cuffs01.py" --face right --godot $godot --materials starter copper iron lunar --output test-results/southeast-corridor-large-right02
Pop-Location
python -B "$work/archive_se_corridor01.py" "$copia/test-results"
~~~

[Recibo](receipt01.json) · [Relatórios brutos e pinos](native01.zip)
