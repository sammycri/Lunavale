# BL-010 — direção e piloto integrado

20/10/2026. **Piloto completo, com parecer independente favorável; encerramento do gate pertence à coordenação.** Escopo exclusivo: docs05/23, `assets/art/pilot_v1/`, cena e testes próprios. Não altera main/world/art_library nem mapas da campanha. E0 foi liberado no commit `ebb3002`, tag `lunavale-e0-2026-10-20`.

## Hipótese e resultado observável

Uma família raster nativa, vista ortográfica superior oblíqua baixa e fachadas voltadas ao sul deve substituir a incompatibilidade entre construções diagonais e quase frontais. A bancada contém herói existente, casa, oficina, árvore ornamental, arco atravessável, terreno/água e poço operável. Câmera, materiais, tamanho, contato e profundidade foram comparados dentro da Godot, em 960×540 sem ampliação de evidência.

Casa e oficina têm beirais horizontais, paredes verticais e topo visível. Usam a mesma densidade do herói: corpo56 nativo =47 lógico, escala global47/56. Não há ajuste de escala por objeto ou quadro. A casa corrigida foi aceita como amostra de arquitetura/densidade pela coordenação e pelo revisor; esse aceite parcial não encerra o conjunto nem aprova o kit regional.

A árvore selecionada tem três massas de copa e porte ornamental de vila. **Não é árvore madura de bosque.** A tentativa192 repetiu a silhueta de bonsai e foi rejeitada. Essa lacuna segue para BL-012 após a geometria/câmera. A lagoa usa cantos Wang nativos e contato derivado do raster; sua forma pequena de bancada não é o desenho de um lago final da campanha.

Sammy confirmou solo inicialmente, co-op/romance em expansão e desktop Windows/Linux/macOS, Web, Android e iOS no primeiro lançamento. F2 mostra reservas de layout para paisagem960×540: margens superior18/laterais24 e duas zonas inferiores160×142. Portas, poço e água de interação ficam fora dessas reservas. Elas não são botões funcionais nem safe areas medidas em aparelho; toque real, dispositivos e exportações têm gates próprios.

## Seleção e proporções

| Elemento | Fonte selecionada | Canvas nativo | Medida funcional | Estado |
|---|---|---:|---|---|
| Casa | `house_02_native.png` |192×192|`door_native=[70,104,33,70]`|Arquitetura aceita parcialmente; integração sob revisão|
| Oficina | `workshop_01.png` |192×192|`door_native=[76,103,32,66]`|Vão retangular inscrito na porta dupla arredondada|
| Árvore | `tree_01_palette.png` |128×128|Base22×12, copa sem contato|Somente ornamental de vila|
| Arco | `arch_02_clean.png` |128×128|`passage_native=[39,44,50,74]`|Pilares separados, passagem real|
| Poço | `well_06.png` |64×64|Base42×11; E a até48 lógicos|Sem cobertura; travessa horizontal acrescentada pelo gerador|
| Terra/grama | `grass_path_02.png` + metadata |128×128|16 tiles nativos32×32|Wang por quatro cantos, sem divisão presumida|
| Água/grama | `water_grass_02_cool.png` + metadata |128×128|16 tiles nativos32×32|Margem raster, reflexos azul-cinza|

`door_native` e `passage_native` significam `[x,y,width,height]` em pixels nativos. Porta útil deve ter **largura≥28 e altura≥60**, contra corpo56 e contato18×10 lógicos. O tamanho do canvas não demonstra esse requisito. `threshold_1x.png` sobrepõe o herói ao limiar para comparar proporções e diz explicitamente que não é entrada jogável. As portas desta bancada são fechadas; aproximações reais usam colisão e ficam diante da base. Interiores e transições não foram implementados aqui.

O piso recebe a base `#6a6b41`, medida no tile original, e grama com alpha0,20–0,35 em três grupos amplos autorais. Terra e margens permanecem opacas. Isso reduz a repetição sem espalhar props ou alterar os pixels da grama. A água plena usa base `#3c5550` e overlay0,4; reflexos mantêm baixo contraste. Bordas têm mais detalhe que o centro, a ser reavaliado em mapas maiores.

## Contratos para BL-013

`manifest.json`, schema1.0.0: perfil de câmera candidato, escala global, luz e `entries`. Props registram `path`, `native_canvas`, `alpha_bbox`, `pivot_native`, `footprints_native`, `sort_offset_native`, `door_native`/`passage_native` quando aplicável, SHA-256, job/derivação e estado de revisão. Bbox mede ocupação; não determina escala.

`DirectionPilotCatalog.definition(id)`, `texture(id)`, `footprints(id,feet)`, `sort_y(id,feet)` e `draw_prop(canvas,id,feet,opacity)` usam esses dados. Contatos são retângulos locais ao pivô transformados pela escala comum. Render mantém canvas/pivô completos. Fonte ausente retorna vazio/null, sem fallback silencioso para arte antiga. O catálogo é do piloto; não substitui automaticamente o catálogo da campanha.

`DirectionPilotTerrain.tile_rects(id)` lê as bounding boxes exatas da metadata Wang, indexadas NW/NE/SW/SE. `wet(world_point)` usa máscaras32×32 preparadas uma vez ao carregar, nunca `get_image/get_pixel` durante cada movimento. Cores de água:27494b,3c5550,426e69,588e85,76a79b. Maioria3×3 elimina falhas pequenas de reflexo e permite até1 pixel nativo de diferença na margem. Tiles de água plena não têm buracos secos; grama plena não vira água. O teste cobre oito padrões curvos e aproximações pelos quatro lados, incluindo validade das origens.

A cena mantém contato do herói com HALF=(9,5), subpassos≤3px, quatro cantos contra água e retângulos de bases. Pés ordenam a profundidade; telhados/copas não bloqueiam. A escala47/56 mantém o corpo atual, mas1 pixel nativo ocupa0,839 lógico e pode produzir shimmer. A alternativa1:1 com corpo56 exige recalibrar câmera/contatos/mundo. **O filme da câmera estática não valida a Camera2D suavizada da campanha.** BL-013 deve comparar essas hipóteses antes de congelar produção; não corrigir por reescala individual.

## Cena operável e evidência

Executar `Godot_v4.7.2-stable_win64_console.exe --path . scenes/art_direction_pilot.tscn`. WASD move, E examina o poço, F1 mostra contato, F2 reservas mobile, F3 compara fontes de casas rejeitadas, Esc fecha. A bancada não chama Game/save/load nem usa save pessoal.

Poço: E próximo inicia observação por1,2s e um pequeno pulso visual na água. Conclusão retorna “Água clara. Poço inspecionado.” E durante a ação ou afastar mais de64 cancela; E distante não inicia. É mecanismo local real de inspeção, sem inventário, recompensa, extração de água ou balde animado. A fonte não tem balde separável e ele não foi inventado como arte provisória.

- `evidence/integrated_1x.png`: conjunto limpo960×540.
- `contacts_1x.png`: bases, corpo e margem raster; `mobile_1x.png`: reservas de layout.
- `threshold_1x.png`: sobreposição de proporção explicitamente rotulada, sem alegar entrada física.
- `well_interaction_1x.png`: retorno real da interação local.
- `roof_back_1x.png`, `canopy_back_1x.png`, `arch_front_1x.png`, `west_shore_1x.png`: fases do percurso.
- `walk.mp4` e `walk.json`:813 quadros a30fps,27,1s,28 destinos, zero falhas. `InputEventKey` → processamento da cena; uma posição inicial declarada e nenhum reposicionamento entre etapas. Aproximação/interação do poço, atrás das duas construções e da copa, arco nos dois sentidos e margem oeste. Tolerância do harness≤2px por eixo, sem afrouxar colisão.
- `geometry.json`: verificações headless de fontes, medidas, rotas contínuas, contatos/água e E real. 149 verificações passaram; não representam teste humano, plataforma ou aceite artístico por si sós.
- `walk_harness_first_attempt.json`: resumo da primeira falha do harness,444 quadros. O alvo a2px em cada eixo não cabia no raio2,1 e os passos4px oscilavam. Corrigiu-se apenas a tolerância. O relatório original completo foi substituído na segunda execução; essa limitação está declarada, sem apresentar o resumo como original.

Capturas são PNGs originais da viewport, sem retoque. Quadros intermediários ficam em `test-results/direction_walk_frames/`; filme e manifest permanecem no pacote. Nenhuma exportação, dispositivo real, descoberta humana ou campanha foi executada por esta bancada.

## Triagem do acervo legado

A classificação não autoriza apagar fontes nem trocar sete mapas nesta etapa. `legacy_inventory.json` registra dimensões, alpha, hashes e origem de24 entradas; não afirma inspeção visual individual de todas. Foram abertas visualmente as duas capturas de Miaupocalipse e os objetos locais house, oak, ruins_arch e well.

| Fonte/família | Direção proposta | Motivo/limite |
|---|---|---|
| house.png, greenhouse, treehouse |Substituir a casa diagonal; revisar as outras individualmente|Duas fachadas isométricas incompatíveis com o sul frontal|
| homes_lume_atlas_v1 home_0/1/2 |Retrabalhar/substituir sob novo padrão|Densidade e volumes variáveis; portas precisam medidas próprias|
| oak, apple_tree, shrub |Referências de volume/paleta|Fontes grandes reduzidas não mantêm a densidade nativa do herói; ornamental não aprova bosque|
| ruins_arch, root_column |Referências construtivas|Novo arco testa vão, alpha e pilares; halo/sombra legados não são padrão|
| grass, dirt, forest_floor, dungeon_floor |Retrabalhar materiais/transições|Ruído universal e pátio liso não formam linguagem; novo Wang é só amostra|
| water, spring, bridge |Revisar plano, margem e escala|Colisão funcional isolada não demonstra coincidência com o desenho|
| well, lamp, fence, rock |Revisar por objeto|Evitar aceitar cobertura diagonal por conveniência|
| outdoor_v3, farm_v5 |Preservar serviço; revisar arte por ambiente|Computador e móveis reais não devem voltar a retângulos lisos|
| Herói motion_v3/v4 |Comparação de corpo; ações pendentes|Piloto não aprova caminhada, ferramentas ou8direções BL-011|
| Rony/Clóvis e22 atlas restantes |Preservar identidade; produção BL-025|Cenário não resolve gestos/rotinas;22 ainda têm4direções|
| Equipamentos, itens e UI |Fora da substituição desta cena|Preservar APIs e validar nos seus gates|

## Fontes, derivação e custo reconciliado

Referências reais abertas: `Miaupocalipse/art/generated/whisker_farm/overview_v02.png` e `seven_tails_grove/gameplay_detail_v02.png`. Elas orientam materiais/volume, sem copiar a inconsistência de câmeras. Não foram enviadas inteiras como referência de uma fonte192, pois o serviço exige referência compatível com o canvas. A oficina recebeu como referência a casa corrigida aceita.

O usuário prefere PixelLab. Pedidos completos, parâmetros, referências, seeds, retornos e falhas estão em `requests/`; originais em `sources/`. Sem base64 duplicada. O teto inicial60 foi ampliado explicitamente pela coordenação para90 incluídas após rejeições mensuráveis. **Saldo inicial977 → final898;79 consumidas; US$0; nenhuma compra.** O contador diário20 não foi somado ao saldo. `ledger.json` reconcilia todos os jobs; três falhas de backend não foram cobradas. Os dois tilesets standard têm custo inferido por deltas de saldo isolados, marcado no ledger; os demais têm recibos de conclusão.

| Pedido | Incluídas cobradas | Decisão |
|---|---:|---|
|house01|6|Rejeitada: porta24×34|
|house02|6|Original23×54 rejeitado; derivação nativa33×70 selecionada|
|house03|9|Rejeitada: porta~30×50 mesmo com canvas256|
|house04|1|Rejeitada: contorno grosso/porta monumental|
|house05|1|Rejeitada: fachada diagonal|
|house06|6|Rejeitada: largura insuficiente e material enfraquecido|
|grass_path01|4|Rejeitado: verde ruidoso/terra estriada|
|grass_path02 Pro|15|Selecionado com composição mais silenciosa|
|tree01|1|Derivação de paleta selecionada como ornamental|
|tree02|1|Rejeitada como árvore madura: três copas isoladas|
|arch01|1|Rejeitado: diagonal/vão pequeno|
|arch02|1|Selecionado após alpha preciso|
|water_grass01|3|Rejeitada: ciano elétrico|
|water_grass02 Pro|15|Selecionada após reflexos frios|
|workshop01|6|Selecionada: frente/porta coerentes|
|well01|1|Rejeitado: cobertura diagonal|
|well02|0|Backend QueuePool timeout|
|well03 e04|0|Backend heavy load, pedido idêntico repetido uma vez|
|well05|1|Rejeitado: cobertura diagonal; bacia obstruída pelo poste|
|well06|1|Selecionado: sem cobertura, frente horizontal|
|**Total**|**79**|**11 abaixo do teto autorizado; novas gerações encerradas**|

Derivações gratuitas e declaradas no PixelArtWorkbench, sem pintar bitmaps por Python e sem redimensionar fontes:

1. Casa02: extensão vertical nativa da parede/porta em16px, preservando telhado; jambas afastadas5px de cada lado e centro preenchido com colunas da própria madeira. Receitas `house_02_native_extension.json` e `house_02_native_width.json`; original intocado, derivada separada.
2. Árvore01:44 cores remapeadas para12 âncoras, sem alterar alpha ou silhueta. `tree_01_palette.json`. Retira laranja/amarelo incompatíveis; não transforma bonsai em árvore madura.
3. Arco02: remoção guardada do preto residual no vão e36pixels ciano soltos. Pedra preservada, `arch_02_alpha*.json`, fonte original retida.
4. Água02:345pixels ocre de reflexos, selecionados por componentes pequenos adjacentes à água e conferidos, convertidos de6a6b41 para426e69. Nenhum pixel do tile de grama plena selecionado. `water_ripple_selection.json` e `water_grass_02_ripples.json`; shoreline/base original preservados.

Workbench custa0 incluídas. Downloads preservam pixels e transparência; alterações nativas têm receitas/IDs, não são descritas como fontes intocadas. SHA-256 selecionados estão no manifest. Rejeições continuam no pacote e não são caminhos de fallback.

## Parecer independente e limites

O revisor independente qa_movimento inspecionou a composição, os PNGs e a sequência temporal do filme e deu parecer favorável ao piloto BL-010, limitado à direção e à árvore ornamental. Confirmou coerência de câmera/material, proporções das portas, passagem do arco e separação da água/reservas touch. Não houve aprovação artística expressa do usuário; a coordenação decide o encerramento do card.

Limites observados pelo revisor: o herói desaparece totalmente atrás das casas/copa; a bancada demonstra ordenação por pés, mas não resolve legibilidade/oclusão da campanha. A aproximação oeste do filme termina em x696 antes da água; ela não comprova encostar na margem. Contato da margem é sustentado pelos testes de varredura e overlay, sem ampliar a alegação do vídeo.

Permanecem fora desta conclusão: câmera dinâmica/pixel grid BL-013, kit completo BL-012, árvore madura, sete exteriores acabados, interiores de24 moradores, rotina/conversa, animações/ferramentas BL-011/025, simulação da campanha, desempenho mobile e certificação de plataformas. Nada nesta cena declara o jogo completo ou visualmente aprovado pelo usuário.

