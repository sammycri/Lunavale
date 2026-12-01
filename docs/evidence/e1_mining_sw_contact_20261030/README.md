# Mineração SW — piloto próprio de contato K2 no chão

**Uma pose estática de fonte starter, aguardando root e revisão independente.** Não há MainK2, ciclo, outros tiers, contato com minério real, alteração de R2/World/Core/mineral ou publicação.

## Referência literal e autoria

`normal_SW_baseline01.json` fixa a publicação normal FCA, K2, relógio475/190ms, corpos, pegas e a picareta SW própria. O bitmap publicado `mining_southwest_projection01/tool01/source01.png`, crop80,0,40,48, segmentos, densidade56, pegas18,35/20,28, working_edge21,15 e rotação−2.6 permanecem literais. Não há ferramenta de outra direção, espelho de SE, projeção nova, esticamento ou edição de alfa.

O contato antigo é Q25 menos12px verticais. Este piloto usa o chão Q25 SW fixo, em coordenadas nativas **(10.937244815719861,81.06275518428014)**, canvas64×96, pivô32,60 e registro real0,0. A origem autorada única da ferramenta é **(23.817938512255985,65.47148423236558)**; palmas reais **(24,65)/(18,70)**. Isso define o gesto intrínseco, sem posição de minério, alvo, pés ou cenário como entrada de autoria. O ângulo publicado foi mantido.

Não se baixou apenas a picareta: tronco, inclinação e os dois antebraços foram autorados no Workbench gratuito. O rosto/coroa SW próprios vêm literalmente do K2 publicado e são transladados como peça rígida(-3,+8) para a postura agachada; as proporções/paleta permanecem próprias, sem reconstrução facial ou espelho de SE. Bolsa e botas usam o corpo SW original, com a âncora dos pés fixa. As mangas ligam os ombros ao punho, e as duas palmas se sobrepõem às terminações dos braços. A prova de identidade da cabeça e dos pixels das botas está em `source_checks02.json`; a legibilidade humana precisa do gate óptico47px.

Draft01 (`51dd6b12-d973-46c6-89d7-3220c085b453`) foi retido pelo próprio autor por braços longos na postura anterior. Fonte02 (`857c2b02-6b30-4f20-9164-319aa651a5a0`) abaixa a postura com tronco/cabeça e encurta o gesto dos braços. Ambas permanecem em `mining_southwest_ground01/native01` e `native02`. Não há IA paga ou pintura raster local; os dois PNGs de runtime são codificação literal das duas camadas NPZ nativas.

## Compositor de revisão restrito

`authored_sw_ground_contact_pose01.gd` é um novo helper review-only, com os algoritmos estritos do compositor estático SE preservados por comparação inversa; muda só identidade/direção e constantes fixas SW64×96/P32,60/Q25. Aceita apenas pickaxe/down_left/K2/47px, duas pegas ativas e fonte com limites/hash declarados. Conserva tolerâncias2px de pegas,0.001 nativo e0.708 de arredondamento. Não lê Game, World, cenário, input, minério ou alvo. O renderer canônico continua recusando `noncanonical_contact`; nenhuma regra normal é relaxada para testar o piloto.

O contrato SE ativo8d3de4ac… está fixado como referência de domínio; seus arquivos ficam intactos. A fonte SW tem dataset próprio. O novo fixture é `assets/art/action_v6/mining_southwest_ground01/fixture_pending02.json`.

## Entrega e gate seguinte

9 verificações de export/identidade e49 verificações de autor/F32/procedência passaram. Em sete origens fracionárias, os máximos previstos são0.294812/0.361604px nas pegas e0.430822px de arredondamento do contato. Isso não é validação nativa nem aceite artístico.

`review_mining_sw_ground_contact01.gd` deriva do ensaio SE estrito: três composições fracionárias reais47px, leitura e pin de PNG/dimensões/pele, adversários de contrato/rig/fonte, recusa pelo renderer normal e foco guardado. Acrescenta crops literais2×/4× e uma captura separada sem corpo, preservando ferramenta e mãos exatamente no mesmo lugar. Nenhum save pessoal ou Main é usado.

Root executará check-only, importação de dois PNGs novos e headless/GPU em pastas novas, seguindo `handoff02.json`. Outro agente deverá avaliar anatomia, braço/pega e ângulo da ferramenta no47px antes de autorizar um MainK2. Só depois virão provas com pedra real, ciclo e materiais. O vão do diagnóstico mining8R2 não é declarado resolvido por esta fonte.
