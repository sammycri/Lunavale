# SE: contato próprio dirigido ao chão — fonte01

Uma pose estática candidata, sem ciclo, tiers ou Main. Não publica arte nem altera alcance, posições, ocupação ou HP. Não houve execução de Godot por este agente.

O SE normal usa contato elevado para a face do minério e foi observado acima da pedra nas capturas75/106 do diagnóstico anterior. A decisão artística desta fonte é um golpe SE fixo no plano do chão: vetor mundial Q25SE `(17.67766953,17.67766953)` a partir dos pés em altura47. Isso não é ajuste à pedra das capturas nem prova de que a ponta toca qualquer minério. A fonte contém canvas80×96, pivot40,60, registro0 e densidade56. Cabeça, pelve, joelhos, cotovelos, antebraços e palmas compõem um agachamento inclinado SE; a coroa foi lida literalmente do idle SE próprio, e a face/franja inferior foi redesenhada para olhar para baixo e à direita. O apoio das botas foi desenhado em torno do pivô lógico fixo, sem transladar o ator ou recortar pelo bbox.

A ferramenta é literalmente `mining_southeast_projection01/tool01/source01.png`, SHAe4b3568c…, recorte `(80,0,40,56)`, pegas `(14,32)/(14,24)`, aresta `(20,14)`, segmentos e rotação2.2655346029916 originais. Não há alongamento, recoloração, escala nova ou deformação. A transformação exata dessa aresta define origem nativa fixa `(51.0758785495,64.9301083127)` e ponta `(61.0627551843,81.0627551843)`. As palmas realmente pintadas são `(51,65)/(57,70)`, ambas com RGBAea894fff. A estimativa preliminar51/64.30 não era a transformação exata dessa ferramenta; ela não entrou no rig final. A origem fracionária é uma constante da fonte, e o compositor aplica somente o arredondamento normal da câmera.

## Arte e compositor

- Fonte: `assets/art/action_v6/mining_reach_pilot01/body/down_right/ground_contact01/`. O Workbench gratuito desenhou manualmente uma vez, IDa0ad0970-1fd3-459c-893e-b59875f69b06. Zero jobs AI eUS$0. A receita e o autor em comandos preservam as decisões; as PNGs/layersNPZ e recibos foram baixados diretamente do resultado. Pillow foi usado somente para ler fontes, conferir pixels e ampliar literalmente duas imagens antigas para inspeção; não pintou os novos sprites.
- `native01/body_base.png`, `hands_front.png` e `equipped.png` têm80×96. As camadas do NPZ equipado conferem com os arquivos corporais e a composição plana. A prévia4× nativa está em `native01/equipped_review4x.png`; a aparência/anatomia permanece candidata, sem aceite independente.
- `rig_still_pending01.json` contém sample13campos, contrato15campos, equipamento literal com identidade de review adaptada e autoridade dos três PNGs com hashes/dimensões. Metadados não alegam aprovação artística.
- `scripts/review/authored_se_ground_contact_pose.gd` é um domínio SE explícito de **contact still**. Exige família `pickaxe`, direção `down_right`, chave2, corpo80×96/pivot40,60/registro0, Q25SE declarado e fixo, duas pegas e ferramenta visível. Não usa alvo, Work.REACH ou FACE_HEIGHT; não resolve pose. Mantém tolerância mundial de pega2px, erro nativo0.001 e arredondamento0.708. Autoridade verifica somente estrutura/bounds; o consumidor autentica os PNGs reais.
- O renderer normal permanece intacto. Seu `prepare` deve recusar este mesmo sample `pickaxe` com `noncanonical_contact`; não se passa família `hoe` nem metadados falsos para contornar essa recusa. Helpers S, material S4, Main e profilefca2 permanecem literais.

## Próximo gate pela coordenação

Executar da pasta ORIGINAL, com diretórios de saída novos:

1. `--headless --path ORIGINAL --script res://tests/review_mining_se_ground_contact01.gd -- --evidence-root=res://test-results/e1_mining_se_contact_20261030/source_headless01/native`
2. Após funcional: `--path ORIGINAL --script res://tests/review_mining_se_ground_contact01.gd -- --capture --evidence-root=res://test-results/e1_mining_se_contact_20261030/source_gpu01/native`

O compositor de fonte verifica SHA e dimensões reais antes de preparar, confere pele nas duas palmas, testa três frações de pés à altura47 e recusa mudanças de pose/ângulo/pivô/registro/canvas/contato, altura, chave, família, direção, identidade, fonte ausente, ferramenta oculta, mão secundária inativa e publicação. Salva somente dois viewports960×540: três composições1× e, depois, os mesmos pixels com cópias literais2×. Esses pés são posições de galeria e não posições escolhidas no mapa. Não há pedra, Game/Main instanciado pelo script, HUD, dano, range ou FX nesta galeria.

Depois da execução e da leitura independente do corpo/mãos/cabo a47, decidir sobre a pose. Somente um aceite limitado desse still permite planejar um ciclo SE ou uma experiência em Main; esta entrega não fornece código dessas etapas. O contato com o minério em aproximações reais, a faixa R8, oclusão e FX continuam sem validação nesta frente.
