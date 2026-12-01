# Enxada W — contato nativo e rig de dois stills

29/10/2026. **Candidato para revisão; sem ciclo, tiers, Main ou publicação aprovados.** Preparação04 permanece aceita somente no seu escopo estático. Os 12 pares E/S/N×4 não mudaram.

O [contato02](../../../assets/art/action_v6/hoe_west_pose01/contact_ground02/full.png) usa o próprio personagem W, com cabeça e torso inclinados, cotovelos desenhados e duas palmas sobre uma haste quase horizontal. A lâmina aponta para o chão à esquerda. A primeira fonte foi preservada, mas retida pelo autor pelo volume excessivo da palma próxima; a segunda altera somente as duas palmas. Corpo, ferramenta e braço próximo são RGBA idênticos entre01/02.

Os 445 pixels opacos da cabeça foram copiados literalmente da fonte própria, deslocados−3,+2 em relação ao offset compartilhado8,0. Todos os pixels opacos dos pés nas linhas48–63 permanecem idênticos e não há novos pixels opacos nessa faixa. Duas operações Workbench gratuitas, zero gerações de IA/US$0. Os downloads PNG/NPZ/GIF foram preservados; a requisição do `recipe.json` remoto expirou, mantendo-se as receitas autorais locais. Os arquivos nativos02 foram recuperados por uma repetição limitada com curl, sem gerar novamente.

O [fixture](../../../assets/art/action_v6/hoe_west_pose01/rig_stills01/fixture.json) contém **apenas dois quadros**, preparação04 e contato02. As camadas exportadas são RGBA literais do NPZ, com composição binária original para a base da preparação. A ferramenta standalone04 é referenciada sem alterações: primary30,44, secondary30,32, cabo terminando45. Contato tem origem nativa40,2377/35,9479, rotação−100,8° e aresta canônica10,2128/60 em canvas80×64/pivot40,60. As palmas desenhadas40,36 e28,38 contêm pele opaca. O [recibo de exportação](../../../assets/art/action_v6/hoe_west_pose01/rig_stills01/export_receipt01.json) documenta o vínculo e os limites.

O preview Workbench aplica os comandos vetoriais da ferramenta conceptual; **não certifica a rasterização do bitmap standalone**. O [harness novo](../../../tests/review_hoe_west_stills.gd) usa o decoder e o SemanticRenderer normais, sem alterar catálogo ou chamar gameplay/save. Verifica as duas pegas em47/56 e pés fracionários; somente o quadro de contato precisa coincidir com a aresta canônica. Com `--capture`, desenha os dois stills reais47 e amplia literalmente o contato3×. Exige PNGs importados, backend gráfico/foco e pasta de evidência nova. Isso não testa uma ação de420ms nem o Main.

Execução pelo root, primeiro headless:

`--headless --path <raiz original> --script res://tests/review_hoe_west_stills.gd -- --evidence-root=res://test-results/e1_hoe_w_contact_20261029/headless01/native`

Depois de importar os seis PNGs novos de `rig_stills01`, a mesma fonte aceita `--capture` sem `--headless`, em outra pasta nova. Fonte do fixture: `5ac99658bdf738303b86e163138ec0a075f8227fa1861ac66c38aecaa5951c38`. Nenhum Godot/janela foi executado pelo autor deste incremento.

O [handoff](source_handoff01.json) fixa as fontes e os arquivos normais atuais. Próximo gate: revisão anatômica e raster/grips dos dois stills. Somente após aceite desse piloto produzir a sequência humana inteira W, com420ms/contato210ms preservados, seguida de quatro tiers e diagonais. A existência deste fixture não libera BL-011.02 nem conclui E1.
