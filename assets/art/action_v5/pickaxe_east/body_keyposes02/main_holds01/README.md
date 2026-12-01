# Quatro holds no Main real: A/B/C1/D2

**Prova estática de anatomia, oclusão, apoio e identidade em47px.** Não é animação, ciclo, continuidade, trajetória, input ou contato físico aprovado. A coordenação e a revisão independente aceitaram C1/D2 como insumos estáticos antes desta prova, mantendo a ressalva de cuff distante curto em47px. As fontes PNG não foram alteradas nesta etapa.

O pacote válido está em `evidence/gpu02/`: `ABCD_clean_Main47_1x.png`, `ABCD_clean_Main47_4x.png`, `ABCD_Main_1x.png`, `ABCD_Main_4x.png`, `review.mp4`, `result.json`, `audit.json`, os180 quadros completos e12 recortes112×112. O vídeo codifica30fps/6s de imagens fixas; os15 quadros de cada hold são pixel a pixel idênticos. Ele não demonstra transições entre chaves.

## Caminho executado e seus limites

`probe_main.gd` herda `scripts/main.gd`. Seu `motion_snapshot` é um seletor **estático declarado** das quatro entradas do fixture, sem relógio físico ou interpolação. `Main._draw`, `draw_character`, `draw_semantic_action`, `semantic_mining_layers`, a ordenação dos objetos do mundo, `SemanticRenderer.prepare/resolve_commands/world_partition/draw_commands`, os sprites e as texturas nativas são os do jogo. Os wrappers só contam chamadas e delegam a implementação original. Não há desenho alternativo do personagem em canvas ou cache de textura injetado.

O fixture existe somente em memória, com `rigid_trajectory=""`, conforme a API estática existente; não fabrica um perfil para invocar MiningPose.bind. O ponto canônico de contato continua no schema porque Renderer o exige, mas não foi usado como alegação de colisão ou alcance destas quatro imagens. O corpo, palms e a PNG rígida continuam nos mesmos64×64/40×56, pivô32,60, registro0,0 e densidade47/56. Não houve CoreAPI, curva, solver, ferramenta/tier novo ou publicação normal.

O mundo/fazenda é o Main normal, com posição declarada700,25;696,25. Objetos/NPCs foram isolados em memória para a inspeção. Há três contextos por chave: `clean`, `ore_front` e `ore_behind`. O cobre é a arte nativa de ProductionKit no registro normal, colocado em hero+(23,6) ou hero+(23,−3). A entrada `active_mining_contact` é uma **fixture sintética de ordenação**, suficiente para executar a fila nativa de frente/atrás; não provém de um golpe, não aplica dano e não comprova que a aresta encosta fisicamente no minério. Corpo/arms continuam no plano dos pés; somente a frente da ferramenta e os cuffs/palmas explicitamente frontais passam ao plano dianteiro. Não se desenha a ferramenta depois de todo o mundo.

## Pegas e fontes

| Chave | Origem e regra de mão | Seleção estática | Quadros clean / frente / atrás |
|---|---|---|---|
|A|Idle original literal. P29,46 real; uma mão no cabo.|0|0 /15 /30|
|B|Bruta00 literal. P41,23 real; secundária livre/inativa.|0,25|45 /60 /75|
|C1|Fonte C com braços/restauração gratuitos já revistos. Duas palmas reais.|0,5|90 /105 /120|
|D2|Fonte D com braços/restauração gratuitos já revistos. Duas palmas reais.|0,75|135 /150 /165|

A/B têm `secondary_active=false`. Por autorização explícita da coordenação, o schema recebe `secondary_hand=P` como **placeholder inerte**, não localização/arte de outra palma. Isso evita apontar para cabelo ou transparência. O relatório mantém `secondary_grip_certified=false` e `secondary_error=null` nessas chaves. Não foi inventada uma mão livre nem aceita a futura transição para duas mãos. C1/D2 mantêm a certificação das palmas reais separadas e o limite existente2px, sem relaxá-lo.

Há três viewIDs do mesmo PNG/mesmos anchors: `carry_whole` e `windup_whole` inteiros atrás do corpo; `low_split` recorta y0..32 na frente e y33..55 atrás, com transform/anchor compartilhados. C1/D2 usam body_base depth−1, arms0 e hands_front20, frente ferramenta10 e cauda−10. Isso evita mover todo o braço para a frente do minério. As palmas são subconjuntos RGBA exatos da arte autorada, sem corpo inteiro duplicado no overlay.

## Verificação e retenção anterior

- `headless03`:1.472 verificações, zero falhas,329 fontes estáveis e importação nativa. Não há prova gráfica headless.
- `gpu02`:2.162 verificações, zero falhas,180 quadros,12 holds;**329 fontes** copiadas e conferidas byte a byte com os hashes de antes/depois e com o disco na auditoria. `audit.json` contém o índice exato; não há redução de escopo para esconder fonte ausente.
- Main executou151 chamadas do método semântico e193 observações da fila de mundo, incluindo warmup. Os frames de cada hold são idênticos; nenhuma transformação/palma foi alterada durante a tomada.
- Teardown limpo, sem retenções de áudio/cena. Slot de save e preferências isolado; nenhum save pessoal foi acessado. `project.godot` permanece com SHA5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06.
- Zero jobs incluídos/pagos ou novos desenhos nesta etapa. O orçamento original da picareta E continua4/6 consumidas; nenhuma nova cobrança.

A primeira tomada `gpu01` foi retida e preservada: um caminho inventado na lista de snapshot, `kit_v1/catalog.json`, não existe. O headless inicial não verificava a existência e deixou o hash vazio passar; o snapshot GPU recusou a cópia. A correção ficou apenas no harness: ler `ProductionKit.PATH` e `mineral_result.path` reais, testar existência/SHA e abortar **antes** da captura se qualquer fonte/cópia recusar. `headless02/03` e `gpu02` são novos diretórios; nada foi regravado retroativamente na tentativa01.

O importador nativo regenerou dois arquivos `.import` do pacote histórico: `idle_reference.png.import` e `idle_reference_inspection_8x.png.import`. Os26 demais arquivos do antigo índice, todos os55 do freeze estático e todos os PNGs de autoria permanecem exatos. Não se alterou o índice histórico para esconder isso nem se restaurou um UID antigo. `ledger.json` registra os hashes antigos/novos; os metadados das nove texturas candidatas atuais estão copiados e indexados **pós-captura**, sem apresentá-los como parte dos329 snapshots de antes/depois.

## Parecer autoral restrito

No Main47, C1/D2 conservam o rosto livre e os punhos abaixo da mandíbula. A preparação B levanta o metal, enquanto D2 baixa as mãos diante do corpo inclinado; os joelhos/coluna continuam mais convincentes do que a base E11 retida do ciclo anterior. Não há salto de registro/apoio entre poses corrigido por bbox: são os mesmos pés das fontes, com as diferenças de heel das brutas já documentadas no pacote anterior.

As duas palmas de C1/D2 leem separadas do rosto e entre si. O cuff distante de C1 é curto, em torno de um pequeno bloco claro no raster47; não o considero prova de um antebraço convincente durante movimento. Neste hold ainda vejo conexão manga→cuff→mão, sem membro solto, inclusive com a oclusão do cobre. Essa ressalva deve voltar ao gate temporal se as imagens forem usadas como keyposes. Não ampliar o ciclo nem tratar esses quatro holds como cobertura de intervalos/primeira colisão.

Próximo gate: parecer da coordenação sobre os holds reais, com a ressalva do cuff, antes de qualquer cronograma, corpo intermediário ou perfil físico novo.
