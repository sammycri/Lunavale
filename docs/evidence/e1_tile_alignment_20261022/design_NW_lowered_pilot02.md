# Proposta focal NW: golpe baixo com dois punhos reais

**Recomendo um único piloto NW, substituindo somente K2/K3 após os gates.** A candidata A fica retida e intacta. NE não entra neste lote. O novo caminho previsto é `assets/art/action_v6/mining_northwest_lowered_pilot01`, dataset `BL01105_northwest_lowered_pilot01`, sobre o perfil A `96716c61638458261826074b4e9139d07ecc29d39ba42037db21b9a8a3801c36`.

A projeção curta é parte do problema, mas a pose alta é outra causa: em A, o eixo entre os punhos de NW continua quase vertical para cima, junto à face. O integrador confirmou que um alias com pegas mais próximas na PNG canônica não baixaria a lâmina: ao alinhar as mãos atuais, a aresta ficaria ainda mais alta. Não proponho alias, troca de anchors, cabeçote novo ou arma maior.

## Storyboard e ownership

LEFT é sempre a mão próxima e primária no extremo curto do cabo; RIGHT é sempre a mão distante, superior em direção ao cabeçote. Essas identidades não serão invertidas para encaixar uma arma. A proposta numérica abaixo descreve atuação futura, não palmas existentes/certificadas.

| Chave / duração | Corpo e mãos | Ferramenta proposta |
| --- | --- | --- |
| K0 / 100 ms | Fonte atual 00 literal; carga alta, LEFT real (18,17); RIGHT já oculta/inativa como no A. | Rig canônico atual literal, +49,40°. |
| K1 / 40 ms | Fonte atual 01 literal; LEFT real (17,19), preparo alto; RIGHT já oculta/inativa. | Rig canônico atual literal, +54,46°. |
| K2 / 40 ms | Nova flexão: cabeça/pescoço avançam para esquerda e baixam; ombros acompanham. LEFT proposta (18,44), RIGHT (16,38), fora da face e contínuas aos antebraços. Quadril/joelhos comprimem levemente, apoios mantidos. | `north_middle` existente, −45°, origem em LEFT. As duas palmas devem aparecer como pele real. |
| K3 / 220 ms | Novo assentamento: cabeça/ombros/punhos descem mais 1 px; quadril/joelhos acompanham sem mover o chão. LEFT (18,45), RIGHT (16,39). Pose distinta de K2. | Mesma projeção, rotação e escala; origem autorada 1 px abaixo. |
| K4 / 75 ms | Fonte atual 04 literal e mão LEFT real (21,45); retorno para idle. | Rig curto atual literal, −90°; a continuidade middle→short deve passar pela composição e pelo Main. |

Cadeias K2: LEFT `(24,32) → (23,39) → (18,44)`; RIGHT `(32,30) → (24,33) → (16,38)`. Em K3, as duas cadeias assentam 1 px. LEFT fica visível no flanco próximo. O braço RIGHT fica atrás do torso enquanto cruza sua projeção e emerge no flanco; não deve ser pintado como faixa de pele no dorso. A fonte deve mostrar os dois punhos de impacto separados de cuffs/orelhas, ligados às mangas. Se a fonte não os mostrar, a candidata fica retida; a guia não vira um socket oculto para fingir pega.

As extensões projetadas propostas são aproximadamente 7,07 + 7,07 px em LEFT e 8,54 + 9,43 px em RIGHT. O braço distante mais estendido é risco a examinar, não anatomia provada por comprimentos. O pescoço proposto é (29,29), ombros (32,30)/(24,32); cabeça e torso se inclinam juntos. A bolsa/alça conservam assinatura, conexão e profundidade. Os tornozelos próprios continuam (35,53)/(28,56), com chão visual y=59, em canvas 64, pivô (32,60), registro (0,0). Não copiar o chão y=57 de N.

## Pré-composição geométrica, sem nova fonte

A projeção `north_middle` já existe nos 12 descritores NW: P=(17,29), S=(20,23), aresta=(16,11). Seus pixels, escala 56, cauda e tiers ficam intactos. A separação nativa de pegas é √45≈6,71 px; a guia entre punhos √40≈6,32 px. A −45°, o secundário transformado fica a cerca de 0,38 px da guia, antes da quantização. A distância P→aresta é aproximadamente 18,03 px, contra 11,05 da curta usada em A e 25,08 da canônica na carga. Isso preserva mais massa visível sem ampliar a ferramenta.

Usei os pés/câmera literais do Main NW e o raster 47/56 existentes, sem alterar alvo ou ator. Para K2, a origem arredondada da ferramenta seria (825,697), aresta ideal aproximadamente (813,72;686,91). Os 79 centros dos três tons metálicos reais da PNG ocupam o envelope x=814,32…827,97 / y=676,23…685,72. K3 desce esse conjunto 1 px. Na pedra registrada o envelope fica na altura do volume/coroa, enquanto a parte útil deixa a região do cabelo para o flanco; isso sustenta a viabilidade a testar. Na pedra normal mais alta o mesmo gesto permanece igual. Não há ajuste por material.

Esse envelope não é um readback GPU, não mede toda a borda/contorno e não certifica contato ou oclusão contra um corpo que ainda não existe. O Main com a nova fonte deverá decidir se a cabeça realmente atinge o volume e se o assentamento tem peso. O valor legado `contact_native`, 140 ms de efeito, 475 ms totais, intenção por tile e câmera permanecem inalterados.

## Pedido inerte e custo

O metadado atual de `animate_with_skeleton_v3` exige **3–15 quadros** e informa **3 quadros = 2 gerações incluídas**; 4–14 custam 3. Portanto não é possível pedir somente dois quadros nessa API. Proponho uma chamada de três: saída 0 como controle K1 (não integrado), saída 1 candidata K2, saída 2 candidata K3. Depois dos gates, os cinco frames lógicos seriam os três antigos literais 0/1/4 e os dois novos aceitos. A API redesenha cada saída; a imagem de referência não é ecoada.

`request_proposed01.json` contém as 18 juntas do idle próprio real e as três poses normalizadas. A referência é exatamente `idle/up_left/00.png`, comprovada pela decodificação do payload. A ação é `empty-handed high-to-low arm exercise`; a descrição contém só aparência e mãos vazias, evitando a geração de ferramenta incorporada. Nenhuma fonte de Stardew é input; a referência local documentada informa carga, atuação corporal, cinco fases e ritmo, não pixels ou coordenadas para copiar.

**Cap solicitado: uma chamada, 2 incluídas, US$ 0, sem retry e sem fallback pago. Ainda não autorizado nem enviado por este plano.** O saldo real será observado e o ledger novo será escrito somente após autorização, antes do envio. Uma eventual união nativa de atlas será proposta depois do aceite corporal, sem autorização presumida. Não houve nenhuma nova operação Workbench, geração, PNG de asset, perfil ou execução de Godot nesta preparação.

Os 16 checks estruturais passaram; isso não aprova anatomia. As 45 fontes do perfil A continuam byte idênticas. Antes de qualquer crédito, root e QA devem revisar as cadeias, o pedido, o envelope e as fontes. Depois de gerar: leitura nativa K1 antigo | K2/K3 novos | K4 antigo, palmas reais, camadas, composição 47/56, precisão e Main por input. Nenhuma expansão NE antes do aceite temporal deste piloto.
