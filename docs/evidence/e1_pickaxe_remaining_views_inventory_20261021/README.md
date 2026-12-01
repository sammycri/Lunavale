# Picareta — insumos das seis vistas restantes

21/10/2026. **Recomendo um único piloto S de ferramenta/rig antes de qualquer corpo novo.** Há corpos genéricos reais nas seis direções, mas não encontrei vista autoral de picareta, perfil próprio ou matriz natural aprovada para S/O/NE/NO/SE/SO nas raízes atuais de autoria. E/N são precedentes de contrato e família visual, sem aprovação transferível. Esta investigação só leu fontes e compôs pranchas CPU literais; não executou Godot, testes, importação, GPU, geração ou alteração normal.

## O que existe nas seis vistas

`inventory.json` contém os nove frames de swing e o idle de cada direção, metadados integrais, proprietários efetivos e hashes. Resolução por substituição de clip inteiro na ordem v3 → actions → v4 → v5, como `ActorMotionCatalog`. O swing efetivo vem de [actions.json](../../../assets/art/motion_v3/actions.json); os idles vêm do catálogo v3. Os corpos são mãos vazias, não recortes da picareta pintada junto do personagem.

| Vista / índice WorkIntent | Fontes próprias existentes | Canvas / pivô do swing | Marcador antigo | Lacuna para mineração |
| --- | --- | --- | --- | --- |
| S / 2 | `motion_v3/hero/idle/down/00.png`; `hero/swing_v3/down/00..08.png` | 64×84 / (32,70) | frame5 | Sem vista S da picareta, duas pegas e trajetória natural própria; minério à frente pode cobrir mãos e botas. |
| O / 4 | `idle/left/00.png`; `swing_v3/left/00..08.png` | 64×84 / (32,70) | frame5 | O frame5 gira fortemente o tronco para costas, com braços abertos; não demonstra golpe lateral pesado ou pega da mão distante. Não espelhar E. |
| NE / 7 | `idle/up_right/00.png`; `swing_v3/up_right/00..08.png` | 64×84 / (32,70) | frame5 | Mão alta ao lado do ombro e outra baixa não constituem uma pega dupla. Falta vista em profundidade e ordem das mãos/torso/cabeçote. |
| NO / 5 | `idle/up_left/00.png`; `swing_v3/up_left/00..08.png` | 68×84 / (34,70) | frame5 | Um braço sobe junto da cabeça; cabo e segundo punho não estão demonstrados. Sua bolsa/alça são próprias, sem flip de NE. |
| SE / 1 | `idle/down_right/00.png`; `swing_v3/down_right/00..08.png` | 64×80 / (32,68) | frame3 | A pose do marcador abre os punhos em vez de demonstrar picareta presa. Falta passagem da haste diante de coxa/base e ordem com minério. |
| SO / 3 | `idle/down_left/00.png`; `swing_v3/down_left/00..08.png` | 64×84 / (32,70) | frame5 | A pose muda a orientação do tronco/rosto em relação ao idle. Falta vista própria, cadeia de braço e leitura da aresta junto da perna. |

Os caminhos abreviados da tabela pertencem a `assets/art/motion_v3/hero/`. Todos usam densidade corporal **47/56**, sem reescala por pose; registro (0,0) nestas seis vistas. Idles: canvas64×64/pivô(32,60). Os swings têm nove quadros, fps24 e `hand_authored=true`: existe **uma mão autoral por frame**, com ângulo e booleano de profundidade; não há `grip_secondary`, `working_edge`, volume de trabalho ou trajetória física de mineração nesses sprites. O marcador antigo é uma chave de swing, não uma janela ativa aprovada.

`{S,O,NE,NO,SE,SO}_legacy_body_refs_1x/3x.png` mostra idle, swing0, marcador antigo e swing8 pelos pivôs/registros literais, nos mesmos pés de calibração. São quatro referências estáticas por direção; não atestam continuidade, palmas ocultas ou peso do ciclo. A [proveniência do swing](../../../assets/art/motion_v3/ACTION_PROVENANCE.md) identifica jobs e fontes originais; seu aceite antigo de sockets não encerra o contrato atual de picareta.

## Equipamento antigo e fontes modernas

O atlas [equipment_v3/equipment_atlas.png](../../../assets/art/equipment_v3/equipment_atlas.png), 1254×1254, contém quatro picaretas verticais por material, **sem seis vistas**. O catálogo declara apenas um `grip` e `draw_height=34`: starter rect(45,656,223,258)/grip(111,193), cobre(350,653,241,262)/(119,196), ferro(660,653,247,263)/(123,196), lunar(976,653,244,263)/(120,196). Sua escala é 34/altura do recorte, cerca de0,129–0,132 mundo/pixel do atlas; não é a densidade nativa47/56 da família nova. Não há aresta, segunda pega ou geometria física que possa ser aprovada só por rotação desse ícone. `hero/hero_pickaxe_v2.png` é ainda mais antigo: corpo e ferramenta juntos em24 recortes/quatro direções, sem equipamento intercambiável por vista; está preservado, mas não é insumo de rig modular.

As únicas fontes autorais isoladas modernas localizadas são as seguintes. `existing_E_N_toolviews_1x/4x.png` mantém seus pixels completos, sem girar, espelhar, esticar ou fingir uma vista S.

| Insumo aceito restritamente | PNG / contrato | Canvas; P / S / aresta | Densidade e limite |
| --- | --- | --- | --- |
| E canônica | [static_01](../../../assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png); [geometria](../../../assets/art/action_v5/pickaxe_east/static_01/geometry_audit.json) | 40×56; (14,32)/(14,24)/(24,9) | 47/56; distância P–aresta25,08 nativos. Família madeira/aço e vista lateral aceitas, não S/O. |
| N curta canônica | [fonte](../../../assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png); [contrato](../../../assets/art/action_v5/pickaxe_north/static_01/tool_contract.json) | 40×40; (14,22)/(17,18)/(13,11) | 47/56; P–aresta11,05 nativos. Escorço próprio, não E comprimida. |
| N longa, preparo | [fonte](../../../assets/art/action_v5/pickaxe_north/projection_keyposes04/long/source_original.png); [contrato](../../../assets/art/action_v5/pickaxe_north/projection_keyposes04/long/contract.json) | 40×48; (18,35)/(20,28)/(18,10) | 47/56; P–aresta25 nativos. Aceite só estático; não relabelar S nem usar a proposta inicial de anchors. |
| N média, preparo | [fonte](../../../assets/art/action_v5/pickaxe_north/projection_keyposes04/middle/source_original.png); [contrato](../../../assets/art/action_v5/pickaxe_north/projection_keyposes04/middle/contract.json) | 40×44; (17,29)/(20,23)/(16,11) | 47/56; P–aresta18,03 nativos. Ponte média→curta ainda não é movimento aprovado. |

E dispõe da [trajetória C1/C2/D2](../../../assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd) e [matriz natural de quatro materiais](../e1_east_keyposes02_curve_input_20261021/README.md). N dispõe do [perfil N03](../../../assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd), seu JSON e [matriz própria](../e1_mineral_family_n03_input_20261021/README.md). São perfis opt-in aprovados no recorte físico, não uma família normal publicada ou um gesto visual concluído. O volume translacional2×3 não gira com a PNG; a equivalência numérica N02/N03 não certifica projeção/oclusão do metal. Os ciclos antigos E39/N47 foram retidos artisticamente. As keyposes/holds posteriores melhoraram os insumos estáticos, sem encerrar ciclos. O [hold D norte](../../../assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold02_native_rig/coordination_review.md) e o [hold E/L](../../../assets/art/action_v5/pickaxe_east/body_keyposes02/late_preparation_main_hold01/coordination_review.md) são endpoints estáticos.

O manifesto normal `action_v5/manifest.json` continua com `actors` e `equipment` vazios no inventário. A existência desses pilotos não equivale a uma vista de picareta normal aprovada.

## O que a enxada S pode fornecer

A [enxada S](../../../assets/art/action_v5/hoe_south_north/south/cycle_01/fixture.json) tem corpo/mascaras e vista próprios; o [parecer independente final](../e1_hoe_sn_independent_20261021/README.md) aceita o piloto histórico inicial. O ledger atual confirma esse aceite, embora a fixture/README antigos mantenham rótulos históricos de candidato. Sua ferramenta é48×80, P(24,24)/S(24,36)/aresta(24,72), com parte útil/cauda e mãos separadas.

Isso fornece referência literal de identidade, compressão de quadril/joelhos e separação cauda→corpo→parte útil→palmas na vista frontal. **Não fornece a picareta S:** a enxada trabalha o chão, a48 pixels nativos de sua pega; o minério trabalha uma face12 pixels acima do solo e pode ocultar o corpo. Não copiar seu comprimento, aresta, contato Q25, gesto de puxar terra ou aceite físico para mineração. Ler seus PNGs como referência antes de redesenhar anatomia é útil; instalar o clip da enxada como picareta não é o próximo piloto.

## Próximo passo único

[PILOTO_S.md](PILOTO_S.md) recomenda um piloto S restrito à vista rígida e guia física, começando por contrato de projeção e duas pegas, antes de autorar corpo. Não há proposta de seis lotes, autorização nova ou job iniciado. Os outros cinco lados permanecem no inventário.

`inventory.py` é um leitor/gerador de pranchas diagnósticas, não teste de gameplay. `inventory.json` registra105 fontes lidas:99 na leitura inicial de `readback.json` e mais seis contratos/perfis no fechamento de `closing_readback.json`. Os hashes identificam os bytes consultados, não um congelamento global do runtime enquanto a coordenação trabalha. `index.json` fecha somente este novo pacote. Fonte histórica, projeto, runtime, catálogo, backlog e ledger não foram editados.
