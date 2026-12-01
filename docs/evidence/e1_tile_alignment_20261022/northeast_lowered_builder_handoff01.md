# NE baixo — builder inerte e compatibilidade

Novo builder `assets/art/action_v6/mining_northeast_lowered_pilot01/integration01/build_pending_profile01.py`, SHA `d2182a578d46fc413d498e507f32741ad688870f42284cb7954a79e2bfdb24e6`. Somente AST Python verificada; não foi executado. Nenhum perfil, atlas, fonte ou operação de engine foi criado nesta preparação.

A base pinada é o perfil NW `de2391c0ca3c9fe1ae1103ddc8b07bb4f1da03c9ef01bc07a84dfd1040622ae7`, família `BL01105_mining_northwest_lowered_pilot01`, com45 fontes e64 descritores. O futuro resultado será família pendente `BL01105_mining_northeast_lowered_pilot01`, dataset `BL01105_northeast_lowered_pilot01`. Não usa a antiga base A. N e NW reparados, assim como as outras cinco vistas, ficam literais; isso não amplia seus aceites anteriores.

## Fontes e contrato autoral

O autor confirmou `source_handoff01.json → clip_patch_handoff01.json → observations01.json`, atlas único320×64 e o manifest real `raw01/manifest01.json` com `job_id` e `originals[{source_output_index,path,sha256}]`. O builder exige esse manifest vinculado ao QA, os três originais distintos por caminho e os hashes reais. Não preenche IDs ausentes.

O controle output0 permanece só evidência. Novo K2 deve ser exatamente output1 e novo K3 exatamente output2 do mesmo job real, por path/SHA/índice. Não há remapeamento se uma fonte falhar. K0/K1/K4 usam os raws NE antigos e os frames inteiros literais, exceto `layers[0].path` do atlas novo; recortes, profundidade, sockets, ferramenta, proveniência das palmas, autoria e fases ficam iguais. As observações dessas três poses também permanecem literais fora do caminho/hash da camada.

K2/K3 exigem middle existente, duas mãos visíveis e ativas, LEFT distante (`camera_relation:far`) na pega primária do extremo curto e RIGHT próxima (`near`) na pega superior. Esse é o ownership a verificar em fonte/QA real, não uma inferência por dois pixels de pele. Coordenadas e rotação vêm das observações aceitas; nenhuma guia numérica foi codificada. Primárias ocultas antigas de K0/K1/K4 continuam guias históricas, sem nova certificação.

Cada recorte `[índice×64,0,64,64]`, profundidade0, precisa coincidir RGBA com seu raw real. Os cinco rasters canônicos são distintos. Toda geometria nativa, canvas, pivô, registro, altura, contato140ms, duração475ms, autores e slots são literais. Não há trajetória ajustada ao alvo ou nova autoridade de dano.

## Descritores e fechamento

O delta adicional autorizado para preparar é explícito: **64→68 descritores**, sem novo PNG de ferramenta. Nos64 existentes, apenas oito `dataset_id` NE mudam: canonical_east e north_short por quatro tiers. Os demais56 descritores ficam inteiros literais.

As quatro novas entradas `up_right_north_middle` são cópias de `up_left_north_middle` do mesmo tier. Só mudam `id` para o prefixo NE, `dataset_id` e `review_status:pending`. PNG, retângulo, âncoras, segmentos, profundidades relativas, cauda, escala e demais campos ficam literais. Não se antecipa `approved` para esses vínculos novos. Middle só entra em K2/K3; as poses protegidas mantêm suas projeções atuais.

Os quatro PNGs middle já pertencem ao fechamento da base. Portanto a conta é **45 − 1 atlas NE antigo + 1 atlas novo = 45**, com44 fontes retidas. Nenhum arquivo antigo é removido; os hashes das fontes e de todas as referências atuais do QA são reconferidos antes/depois da montagem.

## Compatibilidade somente por leitura

- `scripts/review/mining_family.gd:246` aceita `pending` na configuração experimental; `approved` só é obrigatório quando `require_approved=true`. `_view_direction` reconhece `up_right`, e `PROJECTIONS` já possui north_middle. Não há teto64: os conjuntos por tier são comparados entre si e os PNGs únicos definem o índice de fontes.
- `tests/test_mining_family_precision.gd:55`, a galeria estática e o source hygiene percorrem oito vistas, quatro tiers e cinco poses; os160 grupos não aumentam por existir outro descritor. Source hygiene continua exigindo cinco regiões distintas por vista.
- `tests/test_mining_family_publication.gd:51` mantém a prévia de pointer canônico e aprovação integral. Este perfil pendente/experimental não satisfaz esse gate, deliberadamente. Nenhum teste ou catálogo foi alterado.
- O runner NW privado não deve ser reutilizado literalmente: ele exige somente12 rebinds NW e igualdade do conjunto de equipamentos. Um futuro runner NE precisa conferir oito rebinds existentes, quatro defs novas pendentes,68 descritores e45 fontes. Essa é mudança de contrato do runner de ensaio, não do loader/runtime.

CLI futuro: `--handoff-sha`, `--source-rig-qa`, `--qa-sha`, com saída nova opcional. Exige QA atual `approved_source_layers_and_experimental_rig:true`, refs pinadas ao handoff, fragmento, observações, manifest/recibos da geração, raws e atlas. O audit congela todas as refs externas e fontes antes/depois. Somente o root poderá executar após os gates reais; autorização do job de arte não autoriza antecipar atlas, quatro descritores materializados ou perfil.

Produtores/receipts analíticos NW01/02 permanecem intocados. Nenhum aceite de composição, precisão, Main, ciclo, família ou publicação é inferido deste builder.
