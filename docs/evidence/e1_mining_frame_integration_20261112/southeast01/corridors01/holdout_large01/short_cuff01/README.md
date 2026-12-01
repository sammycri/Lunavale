# BL-007.08 — manga de alcance curto no sudeste 2×2

A pose de impacto (+6,+6) recupera as três posturas de alcance curto que partilham a mesma manga. Nas duas sementes e nos quatro níveis, ela fecha 24 dos 48 vãos retidos pelo piloto anterior. A marca continua limitada à célula congelada. [Piloto anterior](../README.md)

| Faixa e passo | Marca em 82424, célula (24,15) | Marca em 84418, célula (5,8) |
| --- | --- | --- |
| −3,25 / 10 | (779; 494) | (171; 270) |
| 0 / 14 | (775,5; 496) | (167,5; 272) |
| +3,25 / 14 | (775; 496,5) | (167; 272,5) |

O novo recorte prolonga a manga verde e deixa o punho exposto junto à palma. A edição altera 49 pixels nativos na ponta do antebraço. A tela passou de 64×96 a 96×96 porque a palma menor ficava fora do limite direito. O destino usa a mesma proporção de 27/32 e a mesma origem. Cabeça, tronco, pernas, pés, fontes das duas palmas e transformação da picareta são preservados. No impacto, a nova manga toca 6 pixels da palma menor e 8 da outra. [Arte assinada](body_short.png) · [Comparação raster a 2×](manga_curta_2x.png) · [Mapa de pixels e hashes](source_receipt01.json)

Os 312 estados raster mantiveram ao menos três pixels de ligação entre cada palma visível e o corpo, sem sobreposição visível com o minério antes de 190 ms. Os 24 golpes completos por teclado resolveram uma vez, cobraram quatro pontos de energia e produziram a mesma marca que a leitura dos pixels dentro da célula. A pose extra só aparece em K2, quando as opções anteriores já falharam em uma célula superior esquerda de cobre 2×2 assinado. Os 520 contatos existentes nas duas sementes permaneceram idênticos.

As posturas −3,25/9, centro/12 e centro/13 continuam retidas nas duas sementes. Os 24 casos restantes exigem um alcance e uma manga mais longos. As posições, o gume e os comandos originais de K2 constam do [laudo de alcance](../receipt01.json).

## Controles e reprodução

As 2.688 leituras anteriores de 1×1 a 30, 60 e 144 Hz e os 1.080 registros e oito golpes nativos do cobre 2×2 das duas colunas coincidiram com os laudos assinados. Na primeira rodada a 60 Hz, a falta de espaço deixou os quatro laudos nativos vazios e interrompeu a gravação do recibo do ferro. A reexecução focal dos quatro materiais produziu os laudos usados na comparação.

A arte é carregada em memória pela bancada privada e validada pelas assinaturas de bytes e pixels. A integração futura deve importar a fonte no destino declarado por `SHORT_CUFF` e declarar `SHORT_CUFF_SIZE` na tabela de tamanhos de `configure_southeast_cuffs`. O módulo `candidate07.gd.txt` conserva as correções de 144 Hz e o alcance (+4,+6). O ensaio ocorreu sem janela e os scripts compartilhados ficaram intactos.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01'
python -B "$work/build_short_cuff01.py"
python -B "$work/run_short_cuff01.py" --godot $godot --output test-results/e1_se_seed_short_cuff_novo
python -B "$work/regress_short_cuff01.py" --project $copia --godot $godot --output southeast-short-regression-novo
~~~

O primeiro executor usa os planos assinados em `cell_mark01`. O segundo exige uma cópia completa cujo diretório de arte pertença à própria cópia. [Recibo nativo](receipt01.json) · [Relatórios brutos](native01.zip)
