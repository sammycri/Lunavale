# Vara, soltura nas vistas de costas

As três vistas de costas receberam poses autorais curtas a 230 ms. O braço de apoio fica atrás do tronco. A pega principal aparece ao lado da cabeça. A vara gira com a ponta visível e muda de projeção antes da soltura.

| Vista | Mudança angular anterior | Mudanças com a pose intermediária | Origem |
| --- | ---: | ---: | --- |
| Norte | 129,2° | 64,8° e 64,4° | [auditoria e prancha](raw_north_bridge_audit01.json), [migração](north_migration01.json) |
| Nordeste | 100,7° | 50,4° e 50,3° | [auditoria e prancha](raw_rear_diagonal_audit01.json), [migração](ne_migration01.json) |
| Noroeste | 94,7° | 48,2° e 46,4° | [auditoria e prancha](raw_rear_diagonal_audit01.json), [migração](nw_migration01.json) |

As três poses conservam os pixels da cabeça e do tronco originais. Os novos pixels das mãos e da vara vieram de dois trabalhos manuais do Workbench. A revisão verificou opacidade na ponta e nas duas pegas. As pranchas incluem a saída por M e N antes do repouso.

O [Main privado sucessor](../../../scripts/review/main_rod_directional_family03.gd) mantém as quatro [poses intermediárias já ensaiadas](../e1_rod_release_bridge_20261111/native_visual_review02.md) e acrescenta as três vistas acima. Leste usa sua fonte anterior. A soltura e o pouso continuam em 270 e 480 ms. O cancelamento entre 230 e 270 ms usa a pose que estava visível e mantém a sessão nativa como autoridade do resultado.

A [bancada](../../../tests/test_rod_directional_family03.gd) e o [registro de 52 fontes adicionais ou reaproveitadas](source_freeze03.json) preparam o ensaio de oito vistas. A [adaptação da bancada](harness_adaptation03.json) preserva os critérios da versão anterior e permite recuperar exatamente o arquivo original a partir das seis substituições registradas. A fluência com linha e boia e o cancelamento nas três novas vistas ainda exigem leitura do ensaio nativo. Nenhuma fonte foi ativada no jogo normal.

