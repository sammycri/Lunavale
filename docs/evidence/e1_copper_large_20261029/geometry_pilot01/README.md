# Cobre 2×2 take02 — primeiro gate técnico

Raiz de execução e arquivos: **C:/Users/Sammy/Documents/ChatGPT/Lunavale Game**, a pasta original. Nenhum caminho deste lote usa o antigo worktree Save5.

A fonte take02 e a variante pending são as mesmas do [parecer artístico favorável](../../e1_copper2x2_20261029/source_art_QA01/review02.md). O [teste novo](../../../../tests/test_copper_large_geometry.gd) primeiro compila esses bytes exatos em `TileResourceGeometry`, sem importar textura ou alterar metadados. Mantém fonte `23d03a8b…`, variante `4f26ffd9…`, QA `8fb9c689…` e as âncoras/altura próprias já autoradas.

O teste confere o raster67×67, alpha nativo, apoio/face opacos, centro de apoio, sort/impacto e a projeção real de `Geometry2D`. Se o compilador recusar, o relatório preserva o código da recusa e o probe geométrico; isso abre investigação, não autoriza mover a fonte/ator ou alterar tolerância.

Um contexto usa o cobre 2×2 que V2 realmente gera com seed efetiva82424, story/andar1, ID `ore:1:1:false:1` e origem `[29,11]`. Quatro queries adicionais exercitam arredondamento/origens positivas e negativas; são consultas geométricas, não instâncias no mapa. Cada uma registra a reserva exata64×64, draw rect, alpha, base, sort e ponto por célula. O feedback por célula usa a face rasa e declara projeção/clamp; pontos distintos não aprovam contato óptico ou faísca.

**Suporte visual não é collider.** A colisão normal de World continua pela reserva lógica64×64 integral. O polígono support autorado representa apoio e projeção visual; não substitui o footprint nem é derivado da caixa alta inteira do alpha. Este teste não executa World, navegação, Main, entrada, dano, recompensa ou arquivo de save.

O perfil continua pending e a publicação é explicitamente recusada pelo gate. Não existe promoção do cobre grande ao catálogo normal, nem expansão para ferro/cristal. A coordenação é a única que executa Godot; a execução ainda está pendente no momento deste handoff.

Após o aceite da compilação exata, o próximo sibling de teste deve consumir o Main normal com picareta publicada e progresso exclusivo, configuração artística explícita dos **dois** tamanhos de cobre (1×1 aceito e2×2take02), e geração V2 verdadeira. `configure_tile_resource_review` seleciona por kind; fornecer só o grande quebraria a apresentação dos pequenos. O percurso não pode mover/remover atores ou inimigos, injetar dano/HP nem usar fonte sintética para obter o acerto. O teste antigo Save5 funcional é referência de fluxo, não evidência automática do novo mineral.
