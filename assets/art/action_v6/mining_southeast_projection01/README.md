# Picareta própria — candidata sudeste

BL-011.05, somente SE/starter. A fonte nativa PixelLab47b5ce3e contém cinco slots40×56 em200×56, quatro desenhos diferentes e sete cores próprias de Lunavale. P14,32 e S14,24; cabo termina emy34. Carga, avanço, contato e retirada têm projeções próprias; K2/K3 compartilham o pitch. Não houve espelhamento nem entrada de pixels extraídos ou da imagem do usuário. Custo0 incluídas/US$0.

`tools/build_mining_direction_fixture.py` criou somente `fixture_pending01.json` e recibo, preservando registro, corpos, palmas, rotações, profundidades e partições de59858. Fixture557819987202fe6e62cc920893528ca0e3cfaef0269547472ceb954555fe243d, PNGe4b3568c7171cad388f346a74dbb139d3b8846b18949203e31b971d8ad72d8ee. Oito fontes únicas,475ms/contact190ms. A ponta principal local20,14 emK2 deriva da projeção escolhida; não houve ajuste de ator/alvo ou escala por quadro.

O [parecer independente](../../../../docs/evidence/e1_tile_alignment_20261022/qa_SE_Lunavale_cycle01_review.md) leu73PNG dos dois ciclos, fontes próprias N/S e corpos/pegas literais. Libera somente próximo Main SE/starter; não aprova contato no cenário, rig global, master, outros tiers, família ou publicação. O rótulo da ampliação intercepta o cabeçote alto emK0/K1; a revisão usou a cópia1× integral e sua ampliação analítica, sem fingir que o cabeçote estivesse visível no trecho sobreposto. O GIF nativo480ms não é o relógio do jogo.

Para abrir a bancada explicitamente, na raiz do projeto:

```powershell
godot --path . --script tests/playtest_mining_direction.gd -- --review-fixture=res://assets/art/action_v6/mining_southeast_projection01/fixture_pending01.json --review-fixture-sha=557819987202fe6e62cc920893528ca0e3cfaef0269547472ceb954555fe243d
```

Substitua `godot` pelo executável instalado se necessário. Bancada não acessa saves nem habilita a candidata no catálogo normal. A próxima entrega é a composição com pedra/vazio no Main, incluindo abordagem diagonal e profundidade literal+10, antes da ampliação dependente.
