# Ícones de inventário e ferramentas

`items_atlas.png` contém 22 ícones originais: os 20 itens de `Content.ITEMS`, mais vara e rede. As quatro famílias de equipamentos reutilizam os recortes existentes de `equipment_v3`, incluindo seus quatro níveis. A semente compartilha o mesmo ícone no inventário e na barra de ferramentas.

A arte foi criada com o `image_gen` integrado. O prompt completo está em `prompt.txt`; a origem e os hashes estão em `provenance.json`. O PNG foi copiado integralmente, preservando seu alfa original. Nenhum pixel foi redesenhado, removido, redimensionado ou fabricado por script.

Os limites reais das linhas do atlas não coincidem com uma grade uniforme de 256 px. `atlas.json` registra retângulos medidos a partir do alfa de cada objeto, com margem e sem sobreposição. O catálogo usa somente `AtlasTexture.region` e `filter_clip`; não grava arquivos recortados. Cores RGB sob alfa zero não aparecem na interface.

`ItemCatalog` é a API de apresentação compartilhada:

- `ids()` retorna somente os 20 IDs de inventário reais.
- `tool_ids()` retorna `hoe`, `seed`, `watering`, `pickaxe`, `sword`, `rod`, `net`, na ordem dos sete slots.
- `texture(id, tier = 0)` retorna uma `Texture2D` reutilizada pelo cache, ou `null` para IDs desconhecidos.
- `metadata(id, tier = 0)` retorna nome, nome curto, descrição, categoria e nome da categoria, preço de venda, uso, ícone, slot, nível e indicadores de consumo, proteção e melhoria.

Nomes e preços dos itens vêm de `Content.ITEMS`. Consumo e venda continuam sendo executados por `Game`; o catálogo apenas descreve essas ações. Nenhuma espécie de coleção foi convertida em item fictício, e itens narrativos mantêm venda bloqueada.

Validação: `tests/test_item_catalog.gd` passou 528 verificações, incluindo comparação com `Game.eat`/`Game.sell` reais e auditoria de alfa/isolamento. A prancha `tests/render_item_catalog.gd` usa as texturas reais em GPU a 32, 40 e 72 px. O resultado está em `test-results/item_catalog.png`; foi inspecionado para legibilidade, silhueta e ausência de vazamento entre ícones.
