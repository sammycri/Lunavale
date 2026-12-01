# Outros elementos: grade, apoio e projeção — auditoria de22/10/2026

Auditoria de código e metadados, com leitura dos PNGs originais para medir alfa. Nenhum motor foi executado e nenhum arquivo de gameplay, arte, teste ou documento comum foi alterado. Esta nota complementa o diagnóstico mineral; não é outro backlog, um aceite artístico ou um novo gate de E1.

O problema não se limita a minerais. Há colecionáveis que já declaram1×1, mas ainda desenham com pivô inferior; cultivos usam uma âncora de plantio diferente do centro; bases de construções e móveis são descritas separadamente do desenho e sem ocupação modular explícita. Ao mesmo tempo, já existem mecanismos corretos de colisão somente na base, passagem e oclusão. Eles devem ser preservados.

## Encaminhamento nos cartões existentes

As prioridades e dependências abaixo são as do [backlog único](../../21_backlog_producao.md). A ordem é de integração dentro das entregas existentes; não cria novos cartões nem condiciona E1 à reconstrução dos sete mapas.

| Grupo / prioridade existente | Evidência e divergência | Encaminhamento e dependência |
| --- | --- | --- |
| Recursos soltos1×1 — P1, primeira amostra da fatia | `World.resources` já declara tamanho e centro, mas erva/flor/fibra usam a mesma imagem de arbusto e pivô de pé. Madeira é um desenho por linhas. Não há descrição comum de apoio/desenho por variante. | **BL-014** registra o contrato no handoff já previsto; **BL-015**, após BL-009/012/013/014, aplica fontes próprias e implantação coerente à pequena rota. **BL-023** amplia depois de BL-022. O piloto mineral e seus tamanhos continuam especificamente em **BL-012.03**. |
| Cultivos e colheita — P1 em E2 | A ação e o save usam a célula correta, porém o ponto gráfico de raiz é `(16,25)` dentro dela. Alguns estágios ultrapassam células vizinhas sem máscara de base que diferencie raiz/fruto e folhas. | **BL-015** compõe os canteiros da fatia; **BL-016**, dependente de BL-007/007.03/008/011/015, já inclui revisar mira, alcance e feedback do ciclo rural. **BL-041**, P2, expande depois de BL-008/016/022/023/039/040; não é o primeiro momento para provar o canteiro básico. |
| Coleta e recompensas no chão — P1 em E2 | Coletáveis estáticos usam proximidade+LOS e E; quebra/morte ainda têm fluxo de recompensa próprio. Ter `tile_size` não torna um coletável um drop físico nem altera automaticamente seu comando. | A colocação e leitura dos coletáveis entram em **BL-015/016**. **BL-019.01** já contém queda, repouso, coleta por proximidade, posição segura, IDs e save; depende de BL-007.03/008/011/015. Não confundir conclusão da ancoragem com entrega desse sistema. |
| Árvores, casas, poços, arcos e cercas — P1 em E2 | O mundo normal usa `World.prop` e bases percentuais. Há metadados nativos melhores no kit, mas não encontrei chamada normal a `add_visual_prop` nos scripts. O kit mínimo aceito não significa conversão global dos mapas. | **BL-014** conserva os metadados e a distinção base/projeção; **BL-015** já exige grade32, bases/vãos e passagem na rota pequena. **BL-023**, após BL-022, converte regiões em lotes. Preservar o aceite restrito de **BL-013**; revalidar apenas os elementos alterados no percurso já previsto. |
| Portais e móveis de duas células — P1 em E2/E3 | Triggers de portas, apoios de móveis e desenhos são valores separados. Dimensões como60/64px não declaram por si só uma reserva2×1. Há móveis com base estreita sob volume alto, o que é legítimo. | A casa e o caminho inicial pertencem a **BL-015**. **BL-024**, dependente de BL-018/022/023, amplia interiores e portas bidirecionais; **BL-046**, P2 e dependente de BL-008/022/024/041/045, trata colocação/remoção e preservação das passagens. Não adiar a primeira casa funcional para BL-046. |

## Recursos não minerais e baús

- [world.gd](../../../scripts/world.gd), linhas331–341: madeira, pedra, erva, flor e fibra são centralizadas com `Grid.center(cell)` e recebem `tile_origin`/`tile_size=ONE`. As células são únicas, mas apenas minerais passam por `_resource_tile_available` (linhas375–388), que reserva caminhos, portais e a célula inteira contra obstáculos. Os demais verificam a posição/corpo no centro; isso não prova que sua imagem ou reserva inteira não atravesse um caminho ou portal.
- [main.gd](../../../scripts/main.gd), linhas2401–2412: madeira é desenhada por linhas; erva/flor/fibra reutilizam `shrub`, tamanho31×32, com apenas a flor recebendo tint. `draw_sprite`, linha2100, posiciona o fundo da imagem em `resource.pos`. O PNG de arbusto1536×1024 tem alfa não zero em `[105,21..1450,998]`. Aplicado ao centro de um tile, ocupa aproximadamente **x2,62..29,76 e y−15,34..15,19**, em coordenadas locais da célula0..32. A invasão norte é uma consequência comprovada desse pivô, semelhante à causa mineral; não é erro da seleção de célula.
- Esses recursos são desenhados antes da lista ordenada (`main.gd:2413`). Para uma pequena coleta de chão isso pode ser adequado; para um arbusto volumétrico a ordenação é outra decisão. A arte final deve declarar qual representação está sendo produzida, sem transformar todos em sólidos.
- Baús de dungeon (`world.gd:417–418`) ainda têm só `pos`, sem os dois campos explícitos de tile. O fallback de `WorldGrid` os associa a1×1; `main.gd:2408–2410` desenha24×20 acima desse ponto, ultrapassando a borda norte da célula em4px. `World.walkable` reserva recursos somente quando `ResourceGeometry.supports(kind)` (`world.gd:435–443`), portanto o baú e as coletas são passáveis hoje. A necessidade de um baú sólido deve ser definida junto da arte/base, não presumida pela caixa inteira da imagem.
- `find_nearest`/`collect_resource` (`main.gd:827–846,1030–1045`) usam48px e LOS para coletas; `ToolRules.resource_request` (`scripts/tool_action_rules.gd:106–109`) exige interação manual. Isso é um domínio de coleta existente, diferente do golpe mineral pela célula. `Game.resource_action_result` (`scripts/game_state.gd:853–893`) mantém IDs, HP e recompensas; a migração para drops permanece em BL-019.01.

## Cultivos: o que é deslocamento e o que pode ser altura

O canteiro lógico coincide: `main.gd:998–999` e `world.gd:573–576` usam x16..23/y18..23 na grade32. O desenho30×30 do solo é uma margem visual, não outro módulo de gameplay. Colher usa a célula de trabalho (`main.gd:851–854`); os estados de cultivo permanecem por célula em `Game.plots`.

`main.gd:2422` planta a raiz gráfica em `cell*32+(16,25)` e ordena por esse mesmo ponto. `FarmVisuals.stage` ([farm_visuals.gd](../../../scripts/farm_visuals.gd), linhas21–35) devolve tamanho e pivô já em pixels de mundo; o desenho não aplica o perfil nativo47/56. O atlas possui escalas herdadas por cultura (`source_scale`), em vez de um conjunto nativo comum.

Medição dos seis cultivos/21estágios do [atlas atual](../../../assets/art/farm_v5/crops_atlas.json), usando o alfa real de cada região, não apenas `visible_bounds` de limiar16:

| Estágio | Limites relativos à célula0..32 | Interpretação limitada |
| --- | --- | --- |
| Nabo maduro | x2,395..29,488; y−0,349..25,349 | Pequena margem/halo do recorte. Não prova falha de ocupação da raiz. |
| Milho maduro | x−5,085..35,643; y−26,541..25,541 | Altura/folhas podem projetar sobre vizinhos; não exigir toda a planta dentro do tile. |
| Abóbora madura | x−6,148..41,335; y−4,478..25,478 | Massa larga requer revisão visual da base/fruto: decidir arte1×1 própria ou variante de extensão correspondente, sem inferir a ocupação pelo bbox das folhas. |

As raízes medidas reproduzem `(16,25)` com erro máximo menor que0,00009px. Portanto não há evidência de um pivô aleatório por estágio; há uma **convenção de plantio ainda diferente do centro lógico `(16,16)`**. BL-016 deve torná-la explícita e confrontar raiz, canteiro, mira e colheita. Mover somente o sprite9px não resolve esse contrato. Cultivos passáveis também não devem ganhar colisão da imagem inteira por consequência desta nota.

## Bases de árvores, construções e objetos discretos

[world.gd](../../../scripts/world.gd), linhas88–136, já separa base de telhado/copa: árvores colidem numa região inferior do tronco; arcos têm dois pilares; casas e poços têm retângulos de apoio. A lista é expandida apenas pelo corpo dos pés em `_ground_walkable` (linhas469–470). `Main.update_occlusion` (linhas807–817) também conserva a passagem atrás das massas elevadas. **Não substituir isso por colisão do alfa, canvas ou teto inteiro.**

O limite atual é a autoria indireta e livre: bases são percentuais de tamanhos desenhados diferentes por região, e não máscaras/reservas modulares declaradas. Exemplos verificáveis:

- Casa inicial: `world.gd:183`, posição `(800,438)`, imagem222×232. O contato percentual gera159,84×62,64, aproximadamente x720,08..879,92/y352,16..414,8; `sort_y=414,8` coincide com a frente dessa base. Não está descrevendo uma ocupação inteira por células. O telhado acima dessa base é projeção permitida.
- Árvore exterior: `world.gd:175–178` escolhe extensão168/178/188 e fonte `oak`/`apple_tree`; os contatos derivam da extensão, não de um tronco medido daquela fonte. O manifesto normal ainda referencia PNGs legados (`assets/art/manifest.json:34,178`). Isso é dívida de implantação/composição, não prova de que o tronco inteiro deixou de funcionar.
- Arco do bosque: `world.gd:217` usa216×150 e dois contatos percentuais. A abertura lógica central tem56,16px antes do corpo do ator; o desenho alto pode atravessar várias células. O problema a resolver é registrar pilares e vão no mesmo plano, não confinar o arco a1×1.
- Cercas: a fazenda usa peças64×48 sem `solid=true` (`world.gd:188–189`); na vila há peças60×45 sólidas (`world.gd:201–202`). A base genérica tem36px de largura; peças espaçadas58px deixam22px de vão físico, suficiente para o corpo de18px. Só a futura comparação com a imagem define se esse vão é intencional. Explicitar cerca decorativa/barreira no lote de BL-015 evita presumir o papel pelo nome.

O kit já oferece `footprints_native`, pivô, porta/vão e ordenação ([visual_prop_geometry.gd](../../../scripts/visual_prop_geometry.gd), linhas10–94). A copa da árvore pode exceder amplamente seu apoio: a árvore madura do kit usa canvas192×192 e contato21×10 nativo. Busca dos usos em `scripts/` encontrou a definição de `World.add_visual_prop` (linha102) e consumidores de `native_visual`, mas nenhum chamador normal que substitua os `prop(...)` dos mapas. Os percursos de bancada e seus aceites restritos permanecem válidos.

Há ainda uma diferença de quantização a não propagar: `Main.draw_visual_prop` (linha2104) arredonda posição/tamanho do rect, enquanto `VisualPropGeometry.footprints/alpha_bounds/sort_y` usa47/56 não arredondado. É uma diferença potencial menor que o desvio mineral de14px; esta leitura não demonstra uma nova falha física. O handoff de BL-014 deve usar o mesmo mapeamento efetivo para os elementos que forem convertidos, preservando a separação entre reserva/base e projeção.

## Portas, móveis e as duas células

`InteriorCatalog` ([interior_catalog.gd](../../../scripts/interior_catalog.gd), linhas27–80) já descreve salas, apoios, destinos e triggers separados. A porta exterior da casa é `Rect2(786,416,28,32)`; a saída interior usa64×24. Eles são triggers funcionais, não tamanhos de arte2×1. `World.boundary_transition` (`world.gd:148–165`) faz travessia pelo movimento; não converter o trigger em colisão nem exigir tecla adicional.

Mobília utiliza encaixe por tamanho e apoio manual (`interior_catalog.gd:87–109`), com desenho ancorado no pé (`scripts/interior_renderer.gd:105–111`). Exemplo: o baú60×54 tem base50×18; a cama76×110 tem base64×56. São volumes sobre bases menores, não provas de reservas2×1/2×2. Nas peças externas, `World.furnishing` (`world.gd:139–142`) e `OutdoorMaterials.draw_furniture` (`scripts/outdoor_materials.gd:27–31`) também guardam apoio e extensão visual em lugares diferentes; mesa com largura64 é outro caso a declarar.

O contrato geral deverá associar cada objeto discreto ao tamanho/máscara da sua **base** e às células de acesso; fontes próprias devem corresponder à orientação/extensão. Para edifícios maiores e vãos, usar máscaras de base e acesso do tamanho necessário, em vez de forçar o helper mineral restrito a no máximo2×2. Elementos de chão passáveis, paredes, troncos, coroas e telhados conservam papéis distintos. A expansão manipulável/salva dos móveis é BL-046; a casa inicial legível e transitável já pertence à fatia de BL-015.

## Limites e rastreabilidade

Não houve percurso novo, medida do collider por alfa, teste de desempenho ou inspeção artística no renderer. Os limites numéricos são cálculos estáticos do desenho atual; não certificam oclusão, qualidade ou colisão de cada imagem. A nota não reabre automaticamente BL-007.05/013 ou os aceites históricos do kit, nem publica variantes. O piloto mineral intacto, o contato contra ele e a seleção no chão continuam nos próprios registros de BL-012.03/011.04.

Fontes principais no momento desta leitura (SHA256; código comum pode avançar depois desta nota):

| Fonte | SHA256 |
| --- | --- |
| `scripts/main.gd` | `6f9eafe26b45eee0c0b5da3abbf6555887efdd1dc3289cb66725376443498e5b` |
| `scripts/world.gd` | `793ad905e52d87573b0b6d24a842630437729598fa236ef9ba17037f2275381d` |
| `scripts/world_grid.gd` | `4fac436b8cd9c7d4cb4364069e90dc81a178968b7c6e93879fac37198b5dbffe` |
| `scripts/farm_visuals.gd` | `46c10c1835410cb8012bb35e4e274c9d2952a12e6d94d263b9722ef500a04f8d` |
| `assets/art/farm_v5/crops_atlas.json` | `c59554e83aca37ee91b333df567ff19eb525790b8a9d015e60f411904a86f503` |
| `assets/art/farm_v5/crops_source.png` | `1c38a15ef4db90337eefcae71c53bbe1d96aeb2ad7609d4e1d1438d6254da7a6` |
| `assets/art/shrub.png` | `895add97be6aa0eb33ccaf0afc98f9f2f2c608fd6cc691d4f1a020ef50f5f7ee` |
| `scripts/visual_prop_geometry.gd` | `0992bf50ae3db345333d0ff3eebfd19cb66731a36487035d54a255a6383d7895` |
| `scripts/interior_catalog.gd` | `082f6d58fd77068d66b18b16aebde1fdde65bbbba8a04ccc2f6da4f799e6ee65` |
| `scripts/interior_renderer.gd` | `a084c92a30b7752ce8ebf4e5ce8d460def88ecca32c939bf41380ceb542be6cc` |

As medidas foram obtidas por leitura de JSON e recortes em memória dos PNGs, sem gravar ou modificar imagens. O uso de `source_scale`/alfa nesta auditoria serve para medir o legado, não recomenda um encaixe dinâmico por bbox para a arte nova.
