# C2 no Main: um hold, três contextos

**Aceite da coordenação restrito ao hold estático C2**, após parecer independente favorável da arte e preflight headless. Não é gesto C1→C2→D2, curva, contato, input, retirada, intervalo, ciclo ou publicação. Nenhuma nova arte ou CoreAPI foi produzida nesta etapa.

Pacote válido `evidence/gpu01/`: `C2_Main_contexts_1x.png`, `C2_Main_contexts_4x.png`, três stills112×112,45 quadros completos960×540, `review.mp4`, `result.json` e `audit.json`. O vídeo tem30fps/1,5s de imagens fixas. Os três grupos de15 quadros são pixel a pixel idênticos; não há transição entre poses.

## Caminho real

O harness novo só seleciona **C2**, sem repetir A/B/C1/D2. `probe_main.gd` herda o Main normal e altera apenas o snapshot estático declarado; os wrappers contam e delegam as chamadas. Main._draw, draw_character/draw_semantic_action, semantic_mining_layers, ordenação dos objetos, SemanticRenderer e importação das texturas são nativos. Não há renderer corporal alternativo ou cache de PNG injetado.

O fixture fica somente em memória, com `rigid_trajectory` vazio, usando a API estática existente sem inventar um profile para MiningPose.bind. Seleção de quadro0 não significa fase física0. Fonte corporal64×64, pivô32,60, registro0,0, escala47/56 e a PNG literal da ferramenta permanecem constantes. Primário26,259;41,996 e secundário33,987;39,925 são palmas reais; `secondary_active=true`, sem placeholder nesta pose. No raster Main, os erros medidos são P≈0,4612px e S≈0,4655px, dentro do limite existente2px.

Contextos: vazio, cobre à frente e cobre atrás do ator. Posição do ator700,25;696,25 e posições do cobre hero+(23,6)/(23,−3) são fixtures declaradas. A entrada synthetic active_mining_contact existe exclusivamente para exercitar a fila de mundo; não vem de colisão ou golpe. Não houve gasto de energia, dano ou movimento. O corpo e os braços ficam no plano dos pés; somente a frente da ferramenta e as camadas frontais de palmas/cuffs passam à frente do minério. A cauda continua atrás do corpo.

## Auditoria e leitura

- Headless:1.345 verificações, zero falhas. Importação nativa sem erros/avisos.
- GPU:1.760 verificações,45 quadros,324 fontes estáveis. Os324 snapshots foram comparados byte a byte com os hashes capturados e com o disco no momento da auditoria. Os quatro `.import` candidatos têm cópia/hash **pós-captura** separados, sem ampliar retroativamente o escopo dos snapshots de antes/depois.
-31 chamadas semânticas e49 observações da fila de mundo, incluindo warmup. Teardown final sem retenções; o áudio ativo foi liberado na desmontagem.
- Slot de save/preferências isolado; nenhum save pessoal acessado. `project.godot` preservado, SHA5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06.
- Zero jobs, incluídas, US$0, PNGs novos ou alteração de runtime. Orçamento original E continua4/6 consumidas.

Leitura autoral e da coordenação: ambas as palmas baixas e cuffs continuam conectados às mangas; cabeça/mandíbula e apoio literais deC1 estão claros. Não vejo novo alongamento ou braço sem origem. O cuff distante é curto em47px, mas tecido/cuff/pele ainda distinguem a mão da haste neste hold. A ordem diante/atrás do cobre é legítima. Isso não resolve a quina geométrica ou a movimentação dos cotovelos entre C1/C2/D2.

Aceite registrado separadamente em `coordination_review.md`; os índices já fechados das estáticas e dos quatro holds anteriores não foram reescritos. Aguarda-se plano de integração da coordenação. Não há autorização de ciclo ou novos corpos por este pacote.
