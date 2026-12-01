# Montagem analítica N — comandos preparados, não executados

Executar somente após o root confirmar o término válido dos dois relatórios Main, com o SHA do perfil experimental e os hashes/fontes estáveis. O runner prevê N/starter60, condições `empty,ore`: dois casos/176PNG por superfície. Nenhum hash de relatório futuro é inventado nesta preparação; os recibos usarão os valores reais após a captura.

Os comandos abaixo partem da raiz do projeto e reutilizam literalmente:

- `docs/evidence/e1_mining_family_20261021/assemble_capture.py` — SHA `1a97e38e5062c6b66cca1b787aaef855572b2563c1b4492e37b48c5b9281ab44`.
- `docs/evidence/e1_tile_alignment_20261022/assemble_material_fulltarget02.py` — SHA `4e947f730cfd5d15280be22d161c8a2fae06186efb86f14af56bff384e196c9b`.
- Helper do segundo produtor `qa_stone01_fulltarget60.py` — SHA `8ae4b0af132e19f15d715b18a91875db62ecd53ca44c6ceb38e8865571eb8360`.

Conferir esses SHA e que todos os seis destinos ainda não existem antes de executar. Cada comando deve terminar com exit0 antes do seguinte. Não mudar script, relatório, cortes, escala, sequência, tempo ou PNG original para satisfazer a montagem.

## Pedra registrada

```powershell
& 'C:/Users/Sammy/AppData/Local/Programs/Python/Python312/python.exe' 'docs/evidence/e1_mining_family_20261021/assemble_capture.py' --report 'res://test-results/north_body01_registered_capture60/timeline.json' --output 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_registered_review60'
```

```powershell
& 'C:/Users/Sammy/AppData/Local/Programs/Python/Python312/python.exe' 'docs/evidence/e1_mining_family_20261021/assemble_capture.py' --report 'res://test-results/north_body01_registered_capture60/timeline.json' --case '*_ore' --output 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_registered_ore_review60'
```

```powershell
& 'C:/Users/Sammy/AppData/Local/Programs/Python/Python312/python.exe' 'docs/evidence/e1_tile_alignment_20261022/assemble_material_fulltarget02.py' --report 'res://test-results/north_body01_registered_capture60/timeline.json' --review 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_registered_ore_review60/manifest.json' --output 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_registered_fulltarget60'
```

## Pedra normal kit_v1

```powershell
& 'C:/Users/Sammy/AppData/Local/Programs/Python/Python312/python.exe' 'docs/evidence/e1_mining_family_20261021/assemble_capture.py' --report 'res://test-results/north_body01_normal_capture60/timeline.json' --output 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_normal_review60'
```

```powershell
& 'C:/Users/Sammy/AppData/Local/Programs/Python/Python312/python.exe' 'docs/evidence/e1_mining_family_20261021/assemble_capture.py' --report 'res://test-results/north_body01_normal_capture60/timeline.json' --case '*_ore' --output 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_normal_ore_review60'
```

```powershell
& 'C:/Users/Sammy/AppData/Local/Programs/Python/Python312/python.exe' 'docs/evidence/e1_tile_alignment_20261022/assemble_material_fulltarget02.py' --report 'res://test-results/north_body01_normal_capture60/timeline.json' --review 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_normal_ore_review60/manifest.json' --output 'res://docs/evidence/e1_tile_alignment_20261022/north_body01_normal_fulltarget60'
```

Conferência posterior por superfície: review completo2casos/176quadros; review de minério e fulltarget1caso/88quadros, com IDs/SHA vinculados ao próprio relatório. A contagem de crops únicos vem do produtor, não desta previsão. O wrapper02 lê somente o caso selecionado de minério e o raster/reserva reais daquele modo; não reutilizar o retângulo registrado na pedra normal. O vazio permanece somente no review original de ator/comandos, sem pedra fantasma.

O recibo posterior deve registrar os SHA de perfil/relatórios/produtores/manifests e o mapa dos352PNG/fontes antes/depois. As montagens são evidência analítica; não certificam palmas ocultas, atuação, rig, contato/ciclo, outros tiers ou publicação. Nenhum comando foi executado nesta entrega.
