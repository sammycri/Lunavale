# Grid e ferramentas — diagnóstico e contrato de transição

**O grid32 já existe, mas o baseline não representa recursos como ocupantes de células.** A fazenda age sobre uma célula; a mineração ainda exigia acertar uma face pequena do minério. A direção nova torna a célula vizinha autoritativa e exige colisão mineral consistente com sua ocupação inteira.

Referência histórica: commit `95d99587`, lido antes das mudanças desta sessão; as linhas históricas abaixo pertencem a esse commit. A coordenação já integra Main/world/WorkIntent v2 no working tree. Essa integração em curso não foi executada nem certificada por este relatório. T1 e o ciclo estão suspensos até o contrato por tile; seus índices anteriores continuam históricos.

## O que já existe no baseline

| Área | Fonte/linhas históricas | Comportamento observado |
|---|---|---|
| Grid | `scripts/world.gd:15`, `:32`, `:338` | Tile32; bounds externos padrão1600×1088 (50×34 células). Mina40×26 do gerador, em1280×832. |
| Fazenda | `scripts/main.gd:823`, `:909`, `:1038`, `:2120`; `scripts/game_state.gd:431` | Canteiros x16..23/y18..23,48 células. Chave persistida `x,y`; alvo vem de WorkIntent. Preview e operação compartilham célula, mas LOS/efeito usavam o pontoQ25. |
| Intenção | `scripts/work_intent.gd:7`, `:21`, `:27` | Reach25, tamanho32, heading quantizado em8 direções. `cell=floor((origin+heading*25)/32)`, origem/tier/região/sequence capturados. |
| Dungeons | `scripts/dungeon_generator.gd:5`, `:46`, `:69`; `scripts/world.gd:354`, `:362` | O minério nasce de uma célula do gerador e vira `pos=(cell+.5)*32`. Só uma célula de navegação é marcada por recurso; não há footprint2×2. |
| Exterior | `scripts/world.gd:310` | Recursos amostrados em passos de8 px, com ID `region:day:index`; não é colocação exata por tile. Distância mínima34 não garante ausência de duas posições na mesma célula32. |
| Arte/geometria mineral | `scripts/main.gd:116`; `scripts/production_kit_catalog.gd:40`; `scripts/resource_geometry.gd:83` | Kit normal carrega quatro perfis reais por hash. A ocupação usa polígonos de base/face, escalados47/56; tamanho de canvas não define tamanho lógico em células. Não há distinção pequena1×1/grande2×2 nos recursos gerados. |
| Movimento | `scripts/main.gd:363`; `scripts/world.gd:16`, `:370`, `:414` | PosiçãoVector2 contínua; input8 direções, corrida/dash; corpo dos pés18×10, subpassos4 px e deslizamento por eixo. Telhado/copa não viram collider inteiro. |

## Onde a mineração contrariava o tile

No caminho normal, `main.gd:830` enumera recursos próximos de Q25 e chama `ResourceGeometry.contact_candidate` (`resource_geometry.gd:185`). A cabeça é um retângulo de4×6 px, centrado em `origin+heading*25−(0,12)` (`:178`); só a interseção com a face elevada concede elegibilidade (`:197`). O desempate é por distância ao impacto e ID, não pelo dono de `intent.cell`.

O piloto com Stroke (`main.gd:855`, `mining_stroke.gd:56`, `:84`) procura a primeira interseção física no caminho autoral e usa probes de visibilidade a cada0,25 px. Isso resolveu casos do contrato antigo, mas não significa “agir na célula inteira”: dentro do mesmo tile uma aproximação pode acertar ou errar segundo a face/pose. Esses testes e evidências ficam históricos; não devem continuar sendo condição de dano do contrato novo.

Há uma segunda incoerência a corrigir junto: a base poligonal estreita (`resource_geometry.gd:161`) permite pés dentro de uma célula ocupada. Se a intenção passa a mirar a célula vizinha, esse jogador poderia ficar na célula da própria pedra e mirar para fora. A coordenação adotou **minerais normais sólidos no footprint inteiro1×1/2×2**, testado contra o corpo dos pés, sem transformar troncos, pilares, casas ou copas em quadrados sólidos. Navegação e remoção precisam atualizar todas as células do mesmo mineral.

## Contrato escolhido e menor integração viável

1. **Uma célula vizinha em8 direções.** `floor(origin/32)+heading_cell_step`, com retângulos semiabertos e floor também no negativo. Q25 permanece somente apresentação; não haverá rejeição radial25 ou por face depois que o indicador oferecer um tile. Exemplo: olhandoSE, Q25 em origem `(2,2)` escolhia a própria célula, em `(20,2)` escolhiaE e em `(20,20)` escolhiaSE. A regra vizinha selecionaSE nos três casos. O alcance lógico agora é explicitamente uma célula, não25 px.
2. **Ocupação por entidade.** `tile_origin:Vector2i` é o canto superior esquerdo e `tile_size` é `(1,1)` ou `(2,2)`. Todas as quatro células de um2×2 apontam para o mesmo ID/HP/recompensa; células adjacentes não pertencem a ele. Sobreposição ou metadata parcial não pode escolher um alvo arbitrário. Adaptador legado usa ID não vazio e `pos` finito para derivar1×1; não inventa metadata para casos inválidos.
3. **Gesto livre, um efeito.** Começar a ação sem consultar alvo continua válido (`main.gd:931`, `:962`). Capturar célula/direção/origem/tier/seed/sequence; no único instante de efeito consultar o ocupante atual **daquela célula**, validar ferramenta, região, HP, remoção e blockers. Consumir pending antes de callbacks, como já ocorre em`:1030`/`:887`; não procurar vizinho se vazio, removido ou recusado. Varredura/face deixam de autorizar dano normal; apresentação pode manter gesto rígido e equipamento capturado.
4. **Barreiras e transação continuam obrigatórias.** `world.has_line_of_sight:442` atualmente amostra `walkable`, ignorando somente o ID do próprio alvo. A integração deve manter paredes/água/outros recursos e impedir cortar a quina entre dois sólidos na diagonal; o destino de LOS deve corresponder à célula selecionada, não ao antigo Q25 em outra célula. `ToolActionRules:21/:92` continua elegibilidade pura; `Game.resource_action_result:853` preserva HP, capacidade, energia e recompensa atômicos. Vazio não é uma coleta.

O ator não é encaixado no grid. A posição de renderização/âncora do objeto deve derivar da colocação lógica, com altura/depth separados da ocupação. Não se estica nem retargeta ferramenta para alcançar centro de entidade2×2. Indicador e efeito devem usar a mesma célula capturada; a célula não muda durante a ação.

## Migração e persistência

`game_state.gd:899` salva plots, removed, HP por ID e estado de dungeon; não salva uma lista completa de posições/footprints dos recursos. `dungeon_persistence.gd:10/:16/:22/:38` vincula IDs ordinais à versão do gerador e ao digest do layout; `dungeon_generator.gd:7` ainda é versão1. Alterar distribuição/ordem ou reservar2×2 não permite reaplicar cegamente o ordinal antigo. Preservar o layout antigo ou migrar identidade explicitamente, com teste de HP parcial/removidos. Colocação2×2 deve reservar os quatro tiles livres, sem sobrepor rota/escada/inimigo/baú.

No exterior, floor de pos legado pode revelar sobreposição antes não expressa. Falhar explicitamente e reparar a colocação de forma versionada; não selecionar um ID aleatório, renumerar recursos silenciosamente ou perder `outdoor_resource_hp`. O savev4 e sua escrita temporária/backup (`game_state.gd:14`, `:922`, `:1028`, `:1104`) não foram alterados nesta frente.

## Superfície entregue e próximo aceite

Nesta frente foram preparados somente `scripts/world_grid.gd` e `tests/test_world_grid.gd`, sem Godot. API real: `SIZE=32`; `cell_at`, `center`, `rect`, `target_cell`; `footprint→Rect2i`; `resource_at→{valid,status,reason_code,resource,footprint,matches,invalid_indices}`. `found` devolve referência original sem mutá-la; `empty` é consulta válida sem alvo; `ambiguous`/`invalid_metadata` não devolvem recurso. Main deve exigir `status=="found"`, além das validações de jogo. Os limites inteiros/sentinel evitam overflow, não restringem o tamanho normal dos mapas.

Próximo aceite: unit puro de bordas±/frações,8 direções, quatro células2×2, vizinhos, removidos, overlap e metadata inválida; depois input real30/60/144 com pedra1×1 e2×2 alinhadas, caminhada contínua até o collider, indicador/efeito iguais, um único HP/custo/recompensa, vazio livre, bloqueio de parede/quina/água, cancelamento/pausa, HP parcial e reload. Não basta trocar expectativa de um teste antigo de face.

Referências a adaptar: `tests/test_work_intent.gd:14` fixa Q25→cell; `tests/test_resource_geometry.gd:109`/`test_mining_sweep.gd:61` certificam face física (históricos); `tests/test_native_resource_flow.gd:100/:229` e `test_native_material_flow.gd` deverão retestar quatro materiais,8 direções, taxas e12 pisos pelo contrato novo; `tests/test_resource_transactions.gd:150` e `test_save_v4.gd` protegem transação/persistência. Reteste novo deve ser separado da prova histórica. Main/world/WorkIntent/action_definitions, helpers e demais testes estão sob coordenação/QA/arte, não foram editados aqui.

Relatório e preparação de código somente. Nenhuma arte, backlog, catálogo, save, snapshot novo, importação, motor ou GPU foi criado/executado por esta investigação.
