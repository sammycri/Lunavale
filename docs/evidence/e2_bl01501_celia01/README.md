# BL-015.01 — Piloto de ambientação da fazenda e praça

Comparação da prévia da E2 no Godot Compatibility, 22/11/2026. O roteiro partiu da tela de título, atravessou a fazenda e a praça, entrou pela soleira e voltou à praça. As duas versões foram capturadas com o herói nas mesmas coordenadas.

| Lugar | Antes | Piloto |
| --- | --- | --- |
| Praça, cozinha e estufa | [Fachada anterior](01_fachada_anterior.png) | [Fachada e pátio](02_fachada_e_patio.png) |
| Casa de Célia | [Sala anterior](03_interior_anterior.png) | [Bancada e cerâmica](04_bancada_e_ceramica.png) |
| Casa do Recomeço | [Quintal anterior](05_fazenda_anterior.png) | [Casa ampliada](06_casa_do_recomeco.png) |
| Ferraria de Bento | [Oficina anterior](07_ferraria_anterior.png) | [Bancada de ferramentas](08_bancada_da_ferraria.png) |

O herói ocupa 47 px de altura no espaço do mundo. A porta passa de 48 para 66 px na fonte, aproximadamente 40 para 55 px no jogo. A largura visível da fachada passa de 191 para 269 px. O terreno mantém células de 32 px. A soleira continua em (800, 352), usando a mesma transição por aproximação. A colisão ocupa a base dividida ao redor da abertura, e o telhado usa a oclusão da prévia. O piso de cerâmica delimita onde Célia prepara chá. A bancada substitui o tampo de mesa reutilizado. [Geometria](../../../assets/art/e2_route/celia_kitchen_v2.geometry.json) · [Terreno](../../../scripts/vertical_slice_terrain.gd) · [Interior](../../../scripts/vertical_slice_interiors.gd)

A Casa do Recomeço passa de 147 para 235 px de largura visível. A porta tem 55 px de altura em jogo, com a soleira original em (800, 448). O recorte preserva o pomar, o galinheiro e a ligação do quintal com o caminho para o plantio. Dentro, o computador antigo identifica a casa de infância. A ferraria e a cozinha têm bancadas próprias e superfícies distintas. A ferraria combina o torno, a bigorna e a forja no piso de lajotas, e a cozinha usa utensílios de chá e cerâmica. [Geometria da casa](../../../assets/art/e2_route/farmhouse_v2.geometry.json) · [Interior da Casa do Recomeço](09_interior_da_casa_do_recomeco.png)

Após integrar o lote, o ensaio da fazenda e praça passou em 120 verificações, incluindo oclusão, liberação da soleira, entrada, salvamento e retorno. O ensaio de movimento dos NPCs passou com travessia de portas, conversa, chuva e Continuação. A rota completa passou em 74 verificações, a pé e correndo. O parecer de ambientação integrada está em BL-022.04, na E7. [Teste de fazenda e praça](../../../tests/test_e2_farm_town.gd) · [Teste de rotinas](../../../tests/test_e2_village_movement.gd) · [Rota completa](../../../tests/test_e2_route_closure.gd)

## Fontes de arte

As duas fachadas e bancadas foram geradas com ImageGen em fundo transparente, usando referências originais de Lunavale. As fontes foram recortadas pelo canal alfa e reduzidas por vizinho mais próximo para manter a densidade do jogo. As bancadas usam áreas visíveis de 120×63 e 132×63 px, com 4 px de margem. [Fachada de Célia](../../../assets/art/e2_route/celia_kitchen_v2.png) · [Casa do Recomeço](../../../assets/art/e2_route/farmhouse_v2.png) · [Balcão de Célia](../../../assets/art/e2_route/celia_tea_counter.png) · [Bancada de Bento](../../../assets/art/e2_route/bento_workbench.png) · [Prompts](prompts.txt)

| Bancada | SHA-256 da imagem de origem | SHA-256 do PNG importado |
| --- | --- | --- |
| Célia | `751dc83c45a1c6986c71c8dcb04162bb61b0c3fec304039a63c964355e123699` | `e9a2181177c1873ea11ada79173c632c64a347f100f169fe23e722bf640d5eb2` |
| Bento | `1cfb36b9abc202b442ccecffbeea87f5502762bd561388af6f87f8c80198574e` | `f9f99054a39b3a7f27cc798e022cb762bcf956efada8f34f2432e5d135031ac6` |
