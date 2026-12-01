# Builder conjunto NE/NW — congelado, não executado

Novo arquivo `assets/art/action_v6/mining_back_repair01/integration01/build_pending_profile01.py`, SHA `c270c63a2eb48f66ab7665c855819d8260b0093d813bc31ac917facc4d39ddd5`. Foi feita somente análise de AST Python; nenhum perfil, audit, PNG, engine ou chamada PixelLab foi gerado/executado. Funções de leitura/hash/observação foram adaptadas do builder N congelado `b9ccb81e…cc6f93`, sem importar/executar ou alterar aquele arquivo.

A base única é o perfil N experimental `ff61821116622e4f3cb682b4813ea37626f238a997ae27ecf16dd4c4e197ebea`. O possível resultado terá família `BL01105_mining_back_repair01`, status pendente, datasets confirmados `BL01105_northeast_body_pilot01` e `BL01105_northwest_body_pilot01`. Não existe hash de perfil futuro nesta entrega.

## Entradas reais exigidas

Cada direção usa seu próprio `assets/art/action_v6/mining_{northeast,northwest}_body_pilot01/`. O autor confirmou o schema do piloto N: `source_handoff01.json` fixa base/dataset e referencia `clip_patch_handoff01.json`; este contém `direction_patches.{up_right|up_left}` com cinco frames completos e referência a `observations01.json`, além dos índices do PNG novo. Não basta o aceite corporal.

O CLI exige seis argumentos reais e explícitos: `--ne-handoff-sha`, `--ne-source-rig-qa`, `--ne-qa-sha`, `--nw-handoff-sha`, `--nw-source-rig-qa`, `--nw-qa-sha`. Cada QA deve ter `approved_source_layers_and_experimental_rig:true` e referências atuais por SHA ao seu handoff/fragmento/observações/raw/atlas. Todos são reconferidos antes da escrita; nenhum SHA futuro é preenchido com stub.

Cada direção entrega **somente um** `atlas01/body_full.png` de320×64, com regiões `[índice×64,0,64,64]`, profundidade0. Cada recorte precisa ser RGBA idêntico ao seu `raw01/00..04.png`, e os cinco rasters devem ser distintos. Palmas visíveis precisam de pixels/RGBA observados; isso não classifica pele sozinho, que depende do QA visual. Primária oculta permanece guia autoral com RGBA nulo, nota e `observed=false`; secundária ativa exige pele realmente observada. Não há máscara frontal artificial.

## Delta e recusas

O fechamento é **49−6+2=45**: remove apenas as referências dos quatro PNGs de corpo NW atuais e dos dois NE, conserva43 fontes e adiciona dois atlas. Os arquivos/provas antigos não são apagados. Os49 PNGs preexistentes também ficam no mapa de integridade antes/depois, inclusive os seis retirados do índice renderizado.

As cinco poses de cada diagonal só recebem novo payload visual (`layers/sockets/tool/palm_provenance`); todos os demais campos/slots/autorias/fases literais, contato140ms, duração475ms e geometria nativa permanecem iguais ao ff618. Cada clip recebe dataset/revisão/status/proveniência próprios. **N novo e E/SE/S/SW/W ficam literais**, incluindo metadados de revisão existentes; isso não renova seus aceites.

Somente20campos de equipamento mudam: oito `dataset_id` NE (duas projeções×quatro tiers) e12 NW (três×quatro). Todos os PNGs, grips, retângulos, escala, segmentos, working edge, IDs e demais campos dos64descritores ficam iguais. As únicas projeções permitidas são as já existentes na respectiva direção; profundidade do gesto−10 atrás do corpo. Se o rig precisar de camada frontal, nova projeção, outro canvas ou alteração de ferramenta, este builder **recusa e fica retido**; não cria fallback nem adapta fontes para passar.

O destino padrão, somente após liberação do root, é um novo `profile_pending01.json` ao lado do builder e seu `_assembly_audit.json`. Saída preexistente é recusada. Fonte/camadas/rig QA só permite essa montagem pendente e os ensaios seguintes: não certifica composição renderizada, contato, ciclo, precisão, família completa ou publicação. Nenhum pointer/runtime/catálogo foi alterado.
