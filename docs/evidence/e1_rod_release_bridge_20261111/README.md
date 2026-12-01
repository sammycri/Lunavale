# Vara, pose intermediária de soltura

A mudança resolve quatro saltos de projeção da primeira versão. Foram desenhadas quatro poses a 230 ms no Workbench manual, cada uma com o corpo direcional original e pegas próprias. A versão anterior continua congelada para comparação.

| Vista | Mudança angular anterior | Com a pose intermediária | Origem |
| --- | ---: | ---: | --- |
| Oeste | 154,7° | 74,0° e 80,7° | [auditoria](raw_west_bridge_audit01.json) e [migração](west_migration01.json) |
| Sul | 180,0° | 91,0° e 89,0° | [migração](south_migration01.json) |
| Sudeste | 152,4° | 77,0° e 75,3° | [migração](se_migration01.json) |
| Sudoeste | 158,6° | 79,3° e 79,3° | [migração](sw_migration01.json) |

As [pranchas das três vistas frontais](raw_front_bridges_audit01.json) e a prancha oeste comparam a preparação, a soltura e o cancelamento com todas as peças em escala fixa. As duas pegas e a ponta da vara conferem com pixels opacos nas quatro poses. Cabeça e corpo são idênticos às bases e o sudoeste preserva as máscaras já corrigidas.

O [leitor](../../../scripts/review/rod_pre_release_bridge01.gd) usa a nova pose de 230 a 270 ms. O [Main privado sucessor](../../../scripts/review/main_rod_directional_family02.gd) mantém o início do gesto, a soltura em 270 ms e o pouso em 480 ms. Cancelar antes de 230 ms continua iniciando na pose K3. Cancelar entre 230 e 270 ms usa a pose intermediária como primeiro quadro e segue para guarda e repouso. O pacote de término continua com oito campos. A sessão nativa continua responsável pelo custo, pela recompensa e pela espera de 350 ms.

A [bancada sucessora](../../../tests/test_rod_directional_family02.gd) conserva a matriz real da [primeira versão](../e1_rod_family_Main_20261111/README.md) e acrescenta doze cancelamentos em 30, 60 e 144 Hz. Os [29 arquivos aditivos fixados](source_freeze02.json) complementam a base. A aprovação artística depende da leitura das capturas nativas com linha e boia. Nenhuma fonte foi ativada no jogo normal.

