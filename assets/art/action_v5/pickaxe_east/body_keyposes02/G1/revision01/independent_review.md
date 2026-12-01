# Revisão independente — G1 estática

**Favorável como insumo estático para o próximo gate coordenado.** Vi C1/G1/C2 nativos1×/4×, composições CPU47 em1×/4× e as camadas isoladas. O braço próximo desce e abre a dobra para fora antes de retornar ao cuff/palma; não parece um bloco deslocado do casaco. O distante mantém raiz de manga, dobra à direita e antebraço voltando à haste. Não vejo cotovelo solto, mão flutuante, terceiro membro ou redução de cabeça para acomodar a ferramenta.

O punho próximo tem contorno claro e compacto, perceptível no pequeno cluster em47. Na estática ele ainda lê como mão/cuff junto à haste, sem romper a manga; sua legibilidade e sobreposição precisam da rasterização Main real. Não tomo a composição CPU como prova de ordenação ou do gesto. A continuidade C1→G1→C2, velocidade, pressão e retirada permanecem abertas.

Conferi diretamente os pixels das palmas: P(28,40) é RGBA(253,183,125,255), S(36,37) é(250,200,145,255). São pele real em `arms.png`, não os pontos geométricos ideais. A origem nativa fixa(28,092266082763672;39,547813415527344) e o grip secundário geométrico(35,819671630859375;37,47726058959961) estão registrados separadamente. A proximidade numérica não certifica por si que a pega pareça natural em animação.

A camada frontal contém63 pixels, bbox[25,35,41,43], todos subconjunto RGBA exato de `arms.png`; cobre punhos/trechos de antebraço, sem copiar rosto ou corpo inteiro. A recomposição core+braços coincide exatamente com o composto. `body_base_reference.png` é byte a byte o core C1, mantendo identidade, botas e apoio. Esses dados sustentam a leitura visual; conectividade e hashes não foram usados como substitutos de anatomia.

`static_fixture.json` delimita uma pose na fase0,451, com preparo autoral desativado; não constitui um clip MiningVisual configurável ou cobertura de intervalos. A ponta/perfil, dimensões40×56, anchors e partição rígida da ferramenta continuam os declarados; esta revisão não executou binder/Renderer/Main nem contato. O risco do retorno0,70→0 em126ms está registrado no parecer do plano e deve ser decidido antes de ampliar o ciclo.

Fontes consultadas: ANATOMY.md, G1_PROPOSAL/PLAN, auditoria de fontes, fixture e pranchas. Os46 arquivos de `handoff_index.json` coincidem com seus hashes; SHA do índice `9628b2efbf5f604bec56409ec8f95b2bcd396083fe0d604ed38d9a227c0a419f`. O índice não foi reescrito e não inclui este parecer posterior. Não houve Godot, nova arte, teste, custo ou alteração de fontes nesta revisão.
