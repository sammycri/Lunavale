# Matriz N: integração preparada

Produtor analítico novo, ainda **não executado**: `assemble_north_projection_matrix01.py`, SHA `d1ddc7cd3abdca8cdff910eb978debb17df34f2dc6c5f22c804f15ecab89502d`. A leitura por AST passou. Não usa Godot, importação, janela, geração de arte ou edição de runtime. O root deve primeiro confirmar o receipt de captura inteiro concluído, com oito jobs e `active_job=null`, e autorizar seu SHA real.

Aceita somente `profile_short_pending02.json` SHA `0433d27cae29361886fe755efa2c8d5522c50fb6b95aa5a7a9f2dae9d128b1fb` (45 fontes/68 definições) ou `profile_middle_pending02.json` SHA `85ec2f9405d391bf120ac6a42fa62e1d812e6157951d832a81dbefbafbed6faf` (45/72). A escolha depende do QA focal real; preparar ambos não aprova nenhum. O wrapper exige `approved_focal_Main=true` e `approved_for_affected_matrix=true` do perfil escolhido.

O wrapper `.local-checkpoints/run_north_projection_matrix01.py` foi relido após o reforço do root, SHA `9053b572f5c17cd0a355cfa56323cc5198839d03267d5da4cfc30b543226f06f`, AST válido. Os problemas iniciais de receipt por truncamento, referências vazias, ausência de freeze dos produtores/variantes e fechamento insuficiente de jobs foram corrigidos antes de executar. Nenhum bloqueio adicional foi identificado para o uso CLI serial exclusivo do root. Ele não é importado pelo produtor analítico.

Após autorização específica do root, o comando futuro é:

```powershell
python docs/evidence/e1_tile_alignment_20261022/assemble_north_projection_matrix01.py --projection short --native-sha <SHA-real-autorizado>
# Trocar short por middle somente se esse for o perfil escolhido pelo QA.
```

O input é `.local-checkpoints/north_projection_{short|middle}_matrix_capture01_jobs.json`. Antes de abrir qualquer relatório ou PNG, o produtor exige seu SHA, conclusão integral e oito labels exatos. Verifica 8 casos por dataset, quatro tiers, N, 60 Hz, vazio/minério, dois ciclos, catálogo e perfil corretos, 704 frames e a integridade de todos os 5.632 PNGs RGBA 960×540 contra o readback pré-encoder. Congela relatórios/logs e seus snapshots inteiros de fontes, além do freeze do wrapper, antes de gerar crops.

Usa literalmente os produtores históricos pinados `assemble_capture.py` e `assemble_material_fulltarget02.py`, com seu helper. Reaproveita apenas funções puras de `assemble_ne_cleanup03_matrix01.py` SHA266893 e `assemble_nw_lowered_matrix03.py` SHA47811 para verificar todos os crops fixos e as células dos boards contra seus originais, preservando tempos e coordenadas. O fulltarget02 é adequado a esta matriz pequena; a extensão03 para recursos grandes não é necessária aqui.

Os 24 destinos novos seguem `north_projection_{short|middle}_matrix_{registered|normal}_{stone|copper|iron|crystal}_{review60|ore_review60|fulltarget60}`. O receipt analítico será `north_projection_{short|middle}_matrix_analysis01.json`, com escrita temporária e substituição atômica. A retomada aceita somente produtor/perfil/receipt/freeze idênticos e confere os outputs já fechados. Diretório parcial sem fechamento permanece preservado e bloqueia repetição silenciosa. Nenhuma conclusão do produtor cria aceite artístico, gate de família ou publicação.
