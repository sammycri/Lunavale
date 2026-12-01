# Piloto NW baixo — builder inerte

O builder foi preparado para revisão, sem executar a montagem: `assets/art/action_v6/mining_northwest_lowered_pilot01/integration01/build_pending_profile01.py`, SHA `4aa6aac8d7fabc5477af61404f02df5461c86970ac312e20e9863cfcf10b0920`. A única verificação executada foi análise de AST Python. Não existe perfil futuro, PNG novo, operação PixelLab ou execução de Godot nesta entrega.

A base pinada é o perfil experimental `96716c61638458261826074b4e9139d07ecc29d39ba42037db21b9a8a3801c36`, da família `BL01105_mining_back_repair01`. Seu parecer Main reteve as diagonais A; não há transferência de aceite de ciclo. O possível resultado será outra família pendente, `BL01105_mining_northwest_lowered_pilot01`, usando o dataset `BL01105_northwest_lowered_pilot01`. As sete outras vistas continuam literais, inclusive NE retida e N novo.

## Entrada e delta permitido

O autor confirmou o encadeamento `source_handoff01.json → clip_patch_handoff01.json → observations01.json` sob o sibling novo. Handoff e fragmento devem fixar a base e o dataset acima. O fragmento contém somente `direction_patches.up_left`, com cinco frames completos e a referência das observações. O CLI exige SHA do handoff, caminho e SHA do QA real; não há valores futuros preenchidos.

O atlas único `atlas01/body_full.png` terá 320×64. Os cinco recortes são `[índice×64,0,64,64]`, profundidade 0. Cada recorte precisa coincidir RGBA com o raw explicitamente observado e os cinco rasters canônicos devem ser distintos, inclusive depois da normalização do RGB de pixels transparentes. Não há duas camadas, atlas frontal vazio ou adaptação de tamanho.

- K0, K1 e K4 conservam o frame inteiro, mudando somente `layers[0].path`. Retângulos, profundidade, sockets, ferramenta, autoria, fase e proveniência das palmas continuam literais. As observações/raws antigos também são preservados, exceto caminho/hash da camada. Os recortes são confrontados tanto com o raw quanto com o atlas anterior.
- K2 e K3 recebem somente o payload visual ligado à fonte e ao QA real. O conjunto de campos, `start_phase`, `authored_key` e os demais dados não visuais continuam literais. As novas coordenadas e a rotação não são preenchidas com as guias do plano.
- K2 e K3 exigem `up_left_north_middle` existente, visível e na profundidade −10. A secundária permanece ativa, com duas testemunhas visíveis: LEFT próxima no extremo curto do cabo; RIGHT distante na pega superior. Se a fonte não sustentar isso, a montagem recusa. Não há opção para ocultar/desativar uma mão a fim de passar.

O job tem três saídas: controle K1 não integrado, candidato K2 e candidato K3. Nas observações de K2/K3, o campo `source_output_index` precisa ser o inteiro 1/2, respectivamente; os caminhos e hashes dos dois raws distintos pertencem ao sibling novo e devem estar vinculados pelo QA. O autor confirmou esse campo e a ordem de saída. Isso identifica a escolha sem inferir o papel pelo nome do arquivo. A autorização recebida pelo autor para gerar os três raws não autoriza atlas, perfil ou execução deste builder.

O fechamento de fontes é **45 − 1 + 1 = 45**: 44 fontes renderizadas permanecem, a referência do atlas NW anterior sai e o atlas novo entra. Arquivos antigos não são apagados. O builder verifica bytes e RGBA canônico de todo o índice, além de congelar também as entradas e referências atuais do QA antes/depois.

Somente os 12 `dataset_id` de equipamento NW mudam: três projeções existentes por quatro tiers. Os 64 descritores conservam PNG, grips, working edge, retângulos, escala e todos os demais campos. Não há alias ou nova projeção. A duração de 475 ms, o efeito aos 140 ms, os cinco slots, `contact_native`, canvas, pivô, registro e altura permanecem literais. Working edge e contact_native não autorizam o dano; a intenção congelada por célula continua sendo responsabilidade do Main inalterado.

## Autorização e execução futura

O parecer exigido deve ter `approved_source_layers_and_experimental_rig:true` e referências atuais por path/SHA ao handoff, fragmento, observações, cinco raws e atlas. RGBA opaco sozinho não classifica pele; anatomia, ownership das mãos, apoio e pose baixa dependem do QA corporal/rig. Aceite corporal isolado ou o parecer estático anterior não liberam a montagem.

Depois desses gates, somente o root poderá invocar o builder com `--handoff-sha`, `--source-rig-qa` e `--qa-sha` reais. O destino padrão é um **novo** `profile_pending01.json` e seu `_assembly_audit.json` na mesma pasta; saídas existentes são recusadas. O builder não instala o resultado nem toca pointer, catálogo, runtime, saves ou projeto.

O runner inerte do root, `.local-checkpoints/run_nw_lowered_pilot01.py`, prevê importação, precisão e composição estática antes de Main. Mesmo uma montagem bem-sucedida continua sem aprovação de composição renderizada, contato, ciclo, controles grandes, matriz completa ou publicação. Nenhum desses ensaios foi executado nesta entrega.

As funções utilitárias de leitura, hash e testemunhos foram copiadas do builder combinado congelado `c270c63a2eb48f66ab7665c855819d8260b0093d813bc31ac917facc4d39ddd5`, sem importá-lo ou executá-lo. Main `90904303…83807`, renderer `81ebbe9e…1d687`, helper `3f4135d5…997a`, projeto `5bb294f9…1d06` e pointer normal `dc0eaa81…74033` foram reconferidos e permanecem nos hashes anteriores. Esta preparação é autoria de integração, não QA externo.
