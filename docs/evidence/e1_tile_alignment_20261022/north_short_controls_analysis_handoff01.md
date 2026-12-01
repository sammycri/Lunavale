# Montagens futuras dos controles N short

Preparado, **não executado**: `assemble_north_short_controls01.py`, SHA `99238cfbbfdd1af31601ea2870b734282d153ea64cb9d52e178a6b0d41f9ce18`, AST válido. Dois modos analíticos separados, sem Godot ou geração de arte. Ambos fixam o perfil short02 SHA `0433d27cae29361886fe755efa2c8d5522c50fb6b95aa5a7a9f2dae9d128b1fb`.

`--stage large` aceita somente `north_projection_short_large_capture01_jobs.json` inteiro concluído: três canônicos completos, 32 casos, 2.816 PNGs. Gera review e fulltarget de cada tamanho, seis montagens. `--stage smoke` aceita somente `north_projection_short_rate_smoke01_jobs.json` concluído: dois catálogos, N, starter, 30/144 Hz, vazio/minério, oito casos. Gera all/ore/fulltarget de cada catálogo, seis montagens, com frames nativos por taxa. Não presume 88 no smoke.

Antes de abrir relatórios/PNGs, exige SHA do receipt autorizado pelo root, `completed=true`, `active_job=null`, labels/perfil/etapa exatos. Depois confere o parecer **posterior à matriz** registrado nesse receipt: path/SHA, perfil, permissão específica para grandes ou smoke, ramo diagnóstico separado. `diagnostic_only` deve ser booleano e permanecer literal no batch e nos jobs; `artistic_acceptance=false` e `publication=false` nunca mudam. Um gate diagnóstico de matriz ou parecer antigo NE59858 não é aceito como autorização desses controles.

Os helpers históricos permanecem literais e pinados: `assemble_capture.py` SHA1a97, `assemble_material_fulltarget03.py` SHA2d927 para os grandes, `assemble_material_fulltarget02.py` SHA4e947 para o smoke e `qa_stone01_fulltarget60.py` SHA8ae. Todos os originais RGBA 960×540 são lidos e conferidos contra readback pré-encoder; cada crop fixo, tempo original e célula de board é verificado contra esses PNGs. O produtor não redesenha, simula, interpola ou recentraliza frames.

Receipts novos: `north_projection_short_large_analysis01.json` e `north_projection_short_rates_analysis01.json`. Saídas grandes: `north_projection_short_large{2x2|2x1|1x2}_{review60|fulltarget60}`. Saídas smoke: `north_projection_short_rates_{registered|normal}_{review|ore_review|fulltarget}`. Entradas, fontes, relatórios, logs, gates e produtores ficam congelados. Recibos usam temporário exclusivo e substituição atômica; interrupções, falhas e diretórios parciais são preservados, impedindo retry silencioso.

Comando futuro, somente após nova autorização do root para um receipt fechado:

```powershell
python docs/evidence/e1_tile_alignment_20261022/assemble_north_short_controls01.py --stage large --native-sha <sha-real-autorizado>
# Ou --stage smoke, com seu receipt e autorização próprios.
```

A matriz pequena já foi montada separadamente: `north_projection_short_matrix_analysis01.json`, SHA `0640382b2e3f38960cabaa0e2a06f2de0aff53b9af6bc40f09ad2b31ccc1cbec`, oito datasets e 24 montagens, sem aceite artístico. Esta preparação não promove a família nem altera o pointer.
