# Próximo perfil NE/NW — fechamento de fontes e delta mínimo

Preparação somente leitura sobre `mining_north_body_pilot01/integration01/profile_pending01.json`, SHA `ff61821116622e4f3cb682b4813ea37626f238a997ae27ecf16dd4c4e197ebea`,49fontes. Nenhum builder, perfil, PNG ou chamada de engine/PixelLab foi criado/executado por esta nota. A integração só poderá ocorrer após fonte+camadas+rig de ambas as diagonais e liberação do root; não é geração ou publicação autorizada.

**Se NE e NW entregarem um atlas fullbody novo cada, o índice será45fontes**, não47: `49 − 4(NW) − 2(NE) + 1 + 1 = 45`. As seis fontes removidas do índice são exclusivas dessas duas vistas; nenhuma aparece nas outras seis vistas ou em descritores de equipamento. Isso foi conferido pela união real de todos os caminhos de `frames[].layers` e dos64descritores, não pelo número nominal de partições por vista. Permanecem43fontes; entram dois atlas. Remover referências não apaga arquivos/provas históricos.

| Vista / fontes renderizadas atuais | Uso na vista | SHA PNG |
|---|---|---|
|NW: `mining_family01/body/up_left/layers/body_base.png`|K0/K1/K2/K4; K2 usa a região antiga x192|`96a2e3ab45704b13b722b3871385cc8b7b3e6d9919e5a07e965363c85ff39634`|
|NW: `mining_family01/body/up_left/layers/hands_front.png`|mesmos quatro slots|`b0161d4e1e907f13a9eb0354dae7077a5f8efe6783fb494a1a5bdc0d58975fd2`|
|NW: `mining_nw_contact01/body/up_left/settle03/partitions01/body_base.png`|K3 reparado, PNG64×64 próprio|`0b64195a75ff91408d12d52858323785b6ee38ef3e8270651d384315c75d8a2b`|
|NW: `mining_nw_contact01/body/up_left/settle03/partitions01/hands_front.png`|K3 reparado, PNG64×64 próprio|`af00a8fcc7360fa28b9a3e95d3e30127b5cb226b2d211b4a731281e5e202eb8a`|
|NE: `mining_family01/body/up_right/layers/body_base.png`|K0..K4, regiões x0/64/128/192/256|`3eb6d3a25a7151ee86e4bf8668c1a2925afa1ffab46955864dc3dc041a1fc800`|
|NE: `mining_family01/body/up_right/layers/hands_front.png`|mesmos cinco slots|`06c8cfa88ef56317b64cfee6928b05b7a66eab5dd175f6db1fedc88cf6c10eea`|

Os caminhos da tabela são relativos a `assets/art/action_v6/`. O índice de bytes e o índice RGBA8 canônico devem ter exatamente o fechamento renderizado de45caminhos, sem os seis caminhos antigos não mais usados, raws de proveniência ou camada frontal vazia. A composição integral320×64 precisa reproduzir literalmente seus cinco raw novos, com cinco regiões64×64 distintas; arquivo/metadata próprios para cada diagonal, sem espelho presumido.

## Datasets e equipamentos afetados

| Vista | Dataset atual | Vínculos de equipamento nos quatro tiers |
|---|---|---|
|NW `up_left`|`BL01105_family01_up_left_raw01`|`up_left_canonical_east`, `up_left_north_middle`, `up_left_north_short`:12descritores|
|NE `up_right`|`BL01105_family01_up_right_raw01`|`up_right_canonical_east`, `up_right_north_short`:8descritores|

Os dois novos IDs de dataset precisam ser fixados explicitamente no handoff autoral/root antes da montagem; esta nota não os inventa. Com dataset novo por diagonal, só esses20campos `equipment[tier][view].dataset_id` mudam. Os64descritores continuam com os mesmos IDs, PNGs, retângulos, grips, segmentos, escala, working edge e demais metadados;44descritores não mudam em campo algum. Nova projeção/view exigiria delta e aprovação separados.

## Preservação e aceite pendente

N novo permanece **literalmente igual ao ff618**, inclusive dataset `BL01105_north_body_pilot01`, atlas único, cinco frames, guias/proveniência, revisão/status e seus oito descritores. O mesmo vale para E/SE/S/SW/W. SHA do JSON N tipado e ordenado (`sort_keys=True,separators=(',',':')`) é `9c35fba8e80449a6c9fa9008c7fb614f0e4febcb5c49bc024c3fe9f64feeef2b`; sua igualdade é proteção de delta, não novo aceite visual ou promoção de status.

NE e NW conservam literalmente os slots/autorias/fases atuais, total475ms, contato140ms, inícios nominais0/100/140/180/400ms, canvas/pivô/registro/altura/contact_native. Somente o payload visual dos cinco frames, revisão/status/dataset e proveniência de cada uma pode receber os novos dados QA. Mãos visíveis exigem pele real e RGBA observados nos novos raw; guias ocultas ficam não observadas/RGBA nulo, sem herdar coordenadas antigas como certificação.

O próximo builder deverá exigir handoffs e QA atuais por SHA, corpo integral/índices exatos e delta dos20dataset_id, mantendo N+cinco vistas literais e família/diagonais pendentes. Depois vêm fonte/precisão/galeria e piloto Main focado antes de ampliar superfícies/tiers/perímetros. Aceites antigos NW de contato ou N do piloto atual não certificam os novos corpos, o conjunto NE/NW ou publicação. O pointer normal não muda.
