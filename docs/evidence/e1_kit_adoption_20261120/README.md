# BL-012 — kit candidato adotável

20/11/2026. Entrega de duas frentes na mesma câmera, escala47/56 e luz superior esquerda: [exterior e props](general01/README.md) e [minerais de grade](minerals01/README.md). A coordenação recebeu parecer independente favorável das composições. A conclusão/estado do cartão pertence ao backlog; este pacote não publica arte, não altera a política de geração e não substitui o gate artístico de Sammy em BL-022.

O [manifesto adotável](adoption_manifest.json) identifica cinco props, os dois terrenos reais e oito fontes minerais com canvas, geometria e SHA. Os [pins de arte](asset_pins.json) preservam os originais; os [pins do runtime](input_pins.json) fixam309 arquivos de entrada. Todos os oito minerais têm camadas autorais NPZ preservadas nas pastas de origem. Nenhum PNG do jogo foi pintado, recolorido, ampliado ou substituído nesta rodada. Custo novo: **0gerações,0créditos,US$0**.

O Main usado nas transações é o original importado do espelho de release, SHA256 `9f841364f693b33e4b932e14b2f3c62508c5d7fb2f3d4db4020acb96a46f8f65`. O manifesto V4 carregado tem SHA256 `5cc7fe6dc513ae4f7377b504f8e528d74fdf500aafe6d9176929daae85b19e23`. A montagem durável está em [stage_verified_mining01.py](../e1_mining_release_verification_20261120/stage_verified_mining01.py) e [seu handoff](../e1_mining_release_verification_20261120/README.md); `test-results/e1_mining_release_verified01` é uma cópia reproduzível, não a única fonte desta evidência.

## Resultado novo

- **464 verificações funcionais:** cinco golpes, quatro cenas/Continuares; grandeHP2→1→0 por células distintas, recompensa única, quatro células liberadas, repetição vazia sem custo; pequenoHP1 e grande removido persistem simultaneamente. Main/World/Game originais; nenhum reposicionamento do ator, dano injetado ou supressão de inimigos neste fluxo.
- **63 verificações do kit:** percurso por entrada real sobre a composição explícita; arco, base do poço/tronco, atrás da casa/copa, margem da água e seleção de oito fontes em arena declarada.
- **208 estados de desenho:**113 do kit (incluindo85 quadros contínuos a30fps) e95 do piso (três gestos a60fps mais estados de persistência). Os comandos saem de cópia literal dos métodos de desenho, na mesma ordenação do Main. Os dados vêm do Main original; a cópia desenhadora não processa entrada nem gameplay.

Estas imagens são **composições offline nearest dos comandos do motor, não screenshots GPU**. Texto/HUD foi omitido; primitivas geométricas têm raster aproximado no compositor. PNGs/recortes/pivôs, transformações, tintas e ordem de camadas são literais. Os filmes não medem desempenho ou input humano. [Recibo com limites](receipt.json).

## Como adotar

1. Consumir `adoption_manifest.json` como handoff de fontes; não promover automaticamente `review_status` dos originais nem copiar a geometria de um tamanho para outro. Todos os arquivos antigos/rejeitados permanecem intactos.
2. Props continuam via `ProductionKitCatalog`; a composição do chão vem de `DirectionPilotTerrain`. O ID real de terra/grama é **path_tiles**, seguido de **water_tiles**. O campo histórico `terrain_ids` do kit_v1 contém `grass_tiles`, inexistente no catálogo referenciado; este handoff corrige a referência sem modificar o legado ou inventar outro atlas.
3. Minerais usam `TileResourceGeometry` e os registros próprios assinados. O pisoV2 demonstrado solicita exclusivamente cobre1×1/2×2 no primeiro andar. A política normal fica inalterada. Ferro/cristal2×2 continuam ausentes; não habilitar2×2 em todos os andares com este conjunto. Pedra e retângulos pertencem à arena/repertório, não foram inseridos na distribuição procedural.
4. O padrão intacto é insumo para BL-019 desgaste/quebra e para composição regional de BL-014. O chão legado da mina nesta prova não recebe aceite de direção de arte; tampouco se afirma reconstrução dos sete mapas.

## Reprodução

Primeiro monte/importe o release com o script durável acima. Depois execute `python docs/evidence/e1_kit_adoption_20261120/source/reproduce.py --godot <Godot_console.exe>`. O reprodutor confere os pins, restaura os auxiliares somente em `test-results/e1_kit_adoption_20261120`, roda headless e grava nova saída funcional. Não escreve no release nem nos assets normais. Os GDScripts arquivados usam `.gd.txt` para não serem importados como código de produção. Os comandos completos e traces estão comprimidos em cada frente, permitindo recompor sem nova execução do motor.

A primeira tentativa local do recorder foi inválida por atribuição de Array sem tipo a um campo tipado. Foi corrigida antes do fluxo final; não está incluída nos PASS. A pasta de tentativa permanece em test-results, sem duplicar logs ou PNGs inválidos no pacote.
