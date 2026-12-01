# BL-011.01 — contrato do piloto de enxada

Status: primeiro E por descrição e segundo E com esqueleto autoral rejeitados; terceira tentativa E de mãos vazias recuperada, com contato7 aceito para avançar e sequência completa em revisão. Nenhuma direção aprovada no gameplay. Sul/norte e lote de oito direções continuam bloqueados pelo parecer do piloto E. Ferramenta e corpo pertencem ao mesmo `dataset_id`; não misturar sprites de outros conjuntos para compensar erro de alcance.

## API e coordenadas

`SemanticMotion.has_clip(actor,family,direction)`, `paths(actor)`, `sample(actor,family,direction,phase)` e `equipment(family,tier,view_id)`. Ausência retorna `{}`/false; não há fallback para swing, outra direção ou outro tier. `paths` é lista única ordenada de todas as imagens do ator e equipamentos compatíveis para pré-carregamento. `reload` existe para ferramentas de autoria/teste, não é chamado por quadro.

`sample` retorna `{valid,revision,dataset_id,review_status,actor,family,direction,frame,frame_count,phase,contact_phase,contact_frame,canvas,pivot,scale_height,layers,sockets,tool,contact_native}`. `layers=[{path,rect:Rect2,depth:int}]`; `sockets={primary_hand:Vector2,secondary_hand:Vector2,secondary_active:bool}`; `tool={view_id,visible,origin:Vector2,rotation:float,depth:int}`. Todos os pontos do corpo, tool.origin e contact_native estão no canvas nativo completo. `tool.origin` coincide com primary_hand. A ferramenta é colocada nessa origem pelo seu grip primário; nenhum campo de escala por quadro existe.

`equipment` retorna `{valid,id,dataset_id,path,rect,grip_primary,grip_secondary,working_edge,working_polygon,scale_height}`. **Os grips, working_edge e working_polygon são locais ao rect da ferramenta**, não ao atlas nem ao canvas do corpo. A escala é uniforme `47/56`, única para corpo e equipamento. Tier altera a arte e atributos, preservando a geometria canônica e dataset. Tier ainda não produzido retorna ausência; não é cópia recolorida silenciosa.

`segments`, quando declarado na vista, retorna `[{rect:Rect2,depth_offset:int}]`, com retângulos **locais à vista inteira**. São partes do mesmo bitmap e compartilham origem/rotação/escala/grips, cobrindo a vista completa sem sobreposição; não são imagens alternativas. Ausência significa vista inteira na profundidade principal; lista vazia é inválida. Nesta enxada, y43–63 é a cauda com offset−20 e y0–42 é a parte principal com offset0. Corpo0, mãos20; tool.depth−10 na antecipação ou10 no contato/recuperação, sem atravessar a cabeça.

Com `s=47/56`, corpo desenhado em `origin+(source-pivot)*s`; ferramenta em `origin+(tool.origin-pivot + R*(tool_point-grip_primary))*s`. `R` contém somente a rotação autoral. Ordenar corpo/tool/recortes de mão ou antebraço por `depth`. A parte frontal é recorte explícito fiel aos pixels originais, não máscara de uma arma desenhada no corpo.

`contact_native = pivot + heading8*(25*56/47)`, independentemente do desenho. Root captura origin/heading/região/tier/célula; renderer recebe apenas família/direção/fase/variante. Nenhuma distância até alvo entra nesta API. `working_edge` pertence à aresta útil real da lâmina, e o polígono descreve sua área; ponta da haste não pode fingir alcance.

## Piloto E e relógio

`hoe_east/reference/geometry.json` registra o plano antes da geração: canvas96×112, pivô(48,72), altura56→47, contato(77.787234,72). Ferramenta40×64, grips(14,42)/(14,30), aresta(28,8), rotação125°. Mãos no impacto: (57.966135,41.030273)/(67.795959,47.913190) no canvas do corpo. Na referência64×64 de pivô(32,60), isso equivale a(41.966135,29.030273)/(51.795959,35.913190). A referência não é aprovação de pose ou animação.

Enxada tem duração0,42s e commit em0,21s. `phase` já vem de ActionDefinitions.body_phase; evento normalizado0,5 seleciona exatamente o quadro de contato. Quadros têm `start_phase` crescente, intervalo fechado à esquerda/aberto à direita; fase1 retém o último, sem loop. Corpo e ferramenta usam o mesmo índice. O sampler não dispara eventos, não aplica efeito e não consulta Game.

Todos os quadros usam canvas/pivô/escala constantes. Importação pode acrescentar margem transparente e um único deslocamento comum ao clipe. Não pode normalizar cada quadro pela bbox, reescalar para acertar Q ou reposicionar pés durante o golpe. Anticipação, contato e recuperação são poses próprias. O primeiro/último repouso deve casar com idle, volume e identidade existentes.

## Gate e custo

Primeiro E com tier starter; só aprovação independente em movimento no motor libera S/N. Inspecionar a1× e ampliado, contato≤2px lógicos, duas mãos reconhecíveis e encaixadas, lâmina com silhueta útil, continuidade de volume/apoio/recuperação. Pausa, mudanças de slot/tier após o início e30/60/144Hz não alteram golpe capturado. Fonte/manifesto/hash e vídeo acompanham parecer; testes de schema não aprovam arte.

Reserva máxima desta frente:10 gerações incluídas, US$0. Saldo compartilhado inicial898; a contabilidade usa recibos por job para separar outras frentes. Ferramenta é autoria manual no PixelLab Workbench gratuito, receita e primeira silhueta rejeitada preservadas. Três chamadas inválidas foram recusadas antes de job: ai_freedom fracionário, frame_count ímpar, subject_description incompatível com V3. Pedido efetivo usa8 frames animados mais1 referência; custo declarado1 geração. Não tratar rejeições de validação nem tentativas artísticas rejeitadas como aprovação.

## Retomada após desligamento e segundo piloto

O job inicial `a28f50b8-d45a-45e9-b071-8e038306e901` terminou no serviço e foi recuperado sem duplicação. As nove fontes intactas estão em `hoe_east/source/frames`, com URLs e hashes. O download inicial por urllib recebeu403; o suporte oficial indicou requests como cliente suportado, que entregou os mesmos PNGs sem autenticação adicional. O saldo885 reconcilia árvore6, pedras5+1 e esta animação1, a partir de898.

A revisão do primeiro E rejeitou mãos fechadas junto ao peito, gesto de pequenos socos e torso frontal no quadro6. A prancha `contact_sheet_review_2x.png` é somente inspeção dos PNGs, não arte derivada de produção. Nenhum desses quadros entrou no catálogo. A saída veio em64×80 e a referência ocupa y12..67; isso não autoriza aplicar automaticamente o pivô do guia64×64 nem normalizar cada quadro pela bbox.

O segundo piloto usa `animate_with_skeleton_v3`, job `44de3a4c-74d2-45fa-a5e4-798ce7a0cbe8`,15 poses de18 juntas. Fonte de referência: idle original64×64, pivô(32,60), altura56. `build_skeleton_guide.py` grava `skeleton_01/guide.json` e a solicitação antes da geração. Tornozelos permanecem nos pixels da fonte; antecipação, descida, contato, puxada e recuperação têm poses distintas, sempre em low top-down/east. As mãos seguem os dois grips rígidos da ferramenta; o quadro7/fase0,5 chega ao ponto canônico(61,787234;60). Cotação e recibo:4 incluídas, dentro das9 restantes; não houve nova direção.

O guia é insumo, não aprovação do resultado. Canvas, alpha, anatomia, identidade, apoios e mãos da saída ainda precisam ser medidos. Qualquer margem ou deslocamento comum de importação será documentado e aplicado igualmente aos quadros, sem reescala ou correção por bbox. Um resultado que não serve à pose continua rejeitado.

A bancada chama o renderer real em47px. Seu close4× agora amplia por nearest os pixels do recorte lógico1× do mesmo quadro, em vez de redesenhar o corpo em188px. O strip também apresenta poses nativas1×. Fases são fixtures explícitas e não provam entrada nem efeito de gameplay; a etapa seguinte precisa do controlador com intenção e contato reais.

## Nova retomada e hipótese de mãos vazias

O esqueleto01 terminou e custou 4 incluídas. Fontes originais 64×64, alpha binário e medições estão preservadas. Coordenação e animação rejeitaram a enxada e terra pintadas junto do corpo nos quadros 4–13, incompatíveis com equipamento trocável. A palavra positiva de ferramenta no rótulo da ação pode ter induzido esse resultado apesar da descrição negativa; isso é hipótese, não fato do serviço. A trajetória autoral antiga também afundava a aresta abaixo do apoio depois do contato e foi corrigida para a nova tentativa.

Antes de enviar outra solicitação após o desligamento, `list_jobs(include_recent=true)` mostrou somente o job conhecido, sem tentativa duplicada. O novo job é `50baadab-159b-4292-924f-d212c3065d84`: 15 quadros, 64×64, custo declarado de 4 incluídas. `build_empty_hand_guide.py` deriva dados de pose sem editar os PNGs. Rótulo neutro `empty handed reach and retract`, aparência positiva de mãos vazias; mesmo contato no quadro 7, puxada no solo nos quadros 7–9 e levantamento na recuperação. Ambos tornozelos permanecem fixos. Fontes resultantes ainda exigem inspeção e nenhum quadro foi publicado.

Esta frente consumiu 9 incluídas, nenhuma pendente, restando 1 da autorização de 10; US$0. Root iniciou uma frente independente de dash em `motion_v5`, com orçamento separado. Variações do saldo da conta não devem ser atribuídas automaticamente à enxada.

## Contato07 de mãos vazias — revisão local antes da sequência

O job `50baadab-159b-4292-924f-d212c3065d84` terminou, cobrou 4 incluídas e entregou 15 PNGs intactos 64×64, alpha 0/255. Fontes, URLs e hashes estão em `skeleton_02/source_frames`. A prancha foi inspecionada nos 15 quadros: corpo/apoiamento preservados e ferramenta/terra ausentes; punho distante encoberto ou fundido ao braço em contato/recuperação. Isso impede tratar a matemática do guia como prova de duas mãos visíveis.

Com autorização da coordenação, foi feita somente uma hipótese local do quadro7 no PixelLab Workbench gratuito. `contact07_body_changes.json` tem 27 atribuições guardadas; outra revisão separa o punho do queixo em 2 pixels. O resultado líquido muda 26 pixels, sem alterar alpha, bbox, canvas ou pivô. A manga chega por trás do antebraço próximo; se a origem anatômica não for legível, essa hipótese deve ser rejeitada. Não existe autorização implícita para pintar pele em todos os sockets ou redesenhar a sequência sem revisão.

`contact07_overlay_changes.json` extrai somente dois punhos e partes dos cuffs, preservando exatamente seus 83 pixels opacos do corpo derivado. Não é cópia do corpo inteiro. O cabo rígido fica entre corpo e essa camada frontal; a ferramenta não é pintada no personagem. `derivation_audit.json` registra a comparação contra a fonte intacta.

`contact07/composed_review_1x.png` usa `Main.draw_semantic_action` e o compositor de produção, com fixture **apenas em memória**. Resolução 960×540, personagem47px e close4× dos mesmos pixels lógicos; erro da aresta0,365px e mãos0,642/0,693px. Dez fontes ficaram estáveis. É uma prova de composição de um quadro, não animação, entrada real ou aceite artístico. Naquela revisão, o cabo traseiro e a leitura do punho precisavam de parecer antes dos outros quadros; o desfecho está registrado abaixo.

## Segunda revisão do contato e sequência candidata

A primeira captura do contato foi rejeitada por cabo atravessando o rosto e permanece em `contact07/attempt01_all_front`, com fixture arquivada cujo SHA corresponde aos bytes CRLF originais. O compositor passou a dividir regiões da mesma fonte. `attempt02_split_handle` preserva cauda atrás do corpo e parte útil à frente, com os mesmos grips/Q/transform. Coordenação aceitou esse quadro para avançar à sequência; isso não encerra o piloto.

`sequence/joined_before.png` junta os15 quadros em320×192, regiões64×64 exatas, sem ampliação; comparação de pixels confirmou cada célula contra a fonte, incluindo o contato7 derivado aceito. Outros12 quadros receberam263 atribuições guardadas de punho/cuff distante, com notas anatômicas por quadro. Não foram movidos ou escalados cabeça, corpo, membros ou pés. Há um único pixel de alpha adicionado no punho do quadro8 em(41,30); nenhum bbox mudou. O contato7 e os dois extremos de idle permanecem idênticos aos insumos. Os recibos Workbench, mudanças e auditorias permitem reproduzir o atlas.

`sequence/hands_atlas.png` é extração exata de946 pixels de punhos/cuffs do atlas corporal, sem duplicar o corpo inteiro. Os quadros0/14 são transparentes nessa camada. `sequence/fixture.json` registra todas as15 poses, pivô(32,60), escala56→47 e início por fase; antecipação1–5 põe ferramenta inteira atrás do corpo, enquanto contato/recuperação usa cauda atrás/parte principal à frente. Produção continua sem clip publicado.

`sequence/evidence/review.mp4`, strip e180 PNGs registram6 segundos a30fps pelo `Main.draw_semantic_action` real, 1× e ampliação dos mesmos pixels, com11 fontes estáveis e nenhum desenho inválido. SHA do filme: `8a8c9932d37bb8ceffc0ff06acd555f8b1b82cfc72f4e86f801de30ce6728e41`. Fases de bancada não são entrada real nem validação de solo/commit. A inspeção temporal independente e o teste posterior no controlador continuam necessários antes de S/N.

O teste `test_semantic_motion.gd -- --candidate` instala somente essa fixture em memória e passou237 verificações, incluindo todos os frames, composição rígida e alpha real da camada de mãos nos dois grips. A execução normal passou147 e confirmou E autoral de produção ausente. Testes geométricos/raster não aprovam anatomia ou animação; resultados candidatos estão explicitamente separados em `sequence/evidence/contract_candidate.*`.
