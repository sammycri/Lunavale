# BL-007.08 — manga de alcance longo no sudeste 2×2

O alcance (+8,+9) fecha os 24 vãos restantes de cobre autoral 2×2 nas sementes 82424 e 84418. Cada postura foi repetida com as picaretas inicial, cobre, ferro e lunar. As 568 posições dessas rotas terminaram com marca na célula selecionada e os 544 contatos aprovados no piloto curto coincidiram integralmente. [Piloto curto](../short_cuff01/README.md)

| Faixa e passo | Marca em 82424, célula (24,15) | Marca em 84418, célula (5,8) |
| --- | --- | --- |
| −3,25 / 9 | (777,5; 495,5) | (169,5; 271,5) |
| 0 / 12 | (775; 496) | (167; 272) |
| 0 / 13 | (775,5; 496,5) | (167,5; 272,5) |

Na preparação, as duas palmas e o cabo acompanham o avanço até (+4,+4). No impacto de 190 ms, o corpo mantém sua origem e a manga cobre a nova extensão do punho. O sprite preserva a tela de 96×96, a proporção de 27/32 e altera 41 pixels nativos na ponta do antebraço. As duas palmas se sobrepõem à manga em 6 e 7 pixels. A 230 ms, a arma e as palmas recuam juntas em sete posições raster entre (+4,+2) e (0,0), com no mínimo três pixels de ligação por palma visível. Os comandos de repouso em 400 ms coincidem com os anteriores. [Manga longa](body_long.png) · [Comparação a 2×](manga_longa_2x.png) · [Pixels e assinaturas](source_receipt01.json)

A prova em Godot usou teclado em uma cópia privada. Houve uma transação por gesto, com custo 4 e marca na mesma coordenada lida no contorno dentro da célula. Oito contatos são pelo vértice do gume e preservam zero pixels sobrepostos no instante de impacto. Os demais têm quatro ou seis pixels sobrepostos. Os 360 estados raster incluem preparação, impacto, recolha e repouso. A picareta se manteve fora do minério nas amostras anteriores a 190 ms.

## Controles e integração

As 2.688 leituras dos quatro materiais 1×1, a 30, 60 e 144 Hz, coincidiram com o arquivo do piloto curto. Também coincidiram os 1.080 registros e oito golpes nativos nas duas colunas assinadas de cobre 2×2. [Recibo](receipt01.json) · [Laudos brutos](native01.zip)

O módulo [candidate08.gd.txt](candidate08.gd.txt) mantém os alcances anteriores e tenta o longo como último recurso da célula superior esquerda de cobre 2×2 assinado. A cabeça e o ponto de trabalho ficam presos à mesma célula. A integração deve importar a imagem para o caminho declarado em LONG_CUFF e declarar LONG_CUFF_SIZE na tabela de configure_southeast_cuffs, preservando SHORT_CUFF. A inspeção visual deste piloto usou composição raster a 1× e 2×. A revisão em janela e a campanha do candidato conjunto pertencem ao próximo ensaio.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01'
$seeds = 'test-results/e1_se_seed_short_cuff02'
$controls = 'test-results/e1_sight_private02/project'
python -B "$work/build_long_cuff01.py"
python -B "$work/run_long_cuff01.py" --project $seeds --godot $godot --output southeast-long-cuff-novo
python -B "$work/regress_long_cuff01.py" --project $controls --godot $godot --output southeast-long-regression-novo
python -B "$work/archive_long_cuff01.py" --baseline "$seeds/test-results" --pilot "$seeds/test-results/southeast-long-cuff-novo" --controls "$controls/test-results/southeast-long-regression-novo"
~~~