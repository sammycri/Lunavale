# Pilotos de tier01 — nove fontes nativas produzidas, QA pendente

Ler `PLAN.md` para o contrato original. Após revisão, a root executou os três jobs nativos abaixo, cada um com três views de material e cinco slots. Os originais baixados estão em `east01|south01|north01/native_sources01/<view>/`. Nada deste diretório foi consumido por reader, fixture, Main ou perfil final.

| Job | Request01 SHA256 | Service_call01 SHA256 |
|---|---|---|
| east01 | `86d9205c45bd25fc47eab889e1b8e2d6c813bc244a59dbb37c445258a262a898` | `8a0ffcf2c8cfced9b4d1b7644529a6df0a018f335b5efe353e459ef535ac7f4e` |
| south01 | `5927540ba4a5ff4ad796881abf0b86bd0985511c5cb33bf2587fafd868089b06` | `0edcf29dd231bc45378298073717baf5f8fbff2e3efde078a01f9376b1512da8` |
| north01 | `b6f30d678c9760d6d7126b00820a96aca9d1255608769f55f25636ea53bce171` | `2f4f4a02f6582ecf41b9e61ef55c39dd81b80fd37ccb631835b1357a0e5da445` |

Cada `service_call01.json` contém o `argv` pronto, recipe JSON literal e `mode=low`; não deve ser reconstruído com escaping de shell. Views e respectivos contratos estão em `contract01.json`: E/S40×56, N48×64, equipamento separado do corpo. São quatro desenhos/cinco slots por tier/direção, com K2/K3 repetindo a ferramenta aprovada; os cinco frames corporais continuam distintos/literais onde a fonte assim os definiu.

`preflight01.json` SHA `72ece135475eb7f7d19bb784eef7ec94d11ee4b795a2e824d8f2cab8bd1c9686` fixa os pedidos, contratos e guardas dos comandos. `source_guard02.json` SHA `bda879e4d4ed09d3d5cc07b41a011f8c03ce651f65ec9a877ad96e3520208a48` complementa com29 fontes estáveis, incluindo PNGs corporais/idle, e confere três padrões espaciais distintos por pose **desconsiderando todas as cores**. Isso prova diferença de comandos do hardware, sem alegar boa leitura artística ou saída raster correta.

`source_handoff01.json` SHA `4dc2826ebaee5ea465692208f34d9f4d228d817588d6714fff08eee725920f81` fixa os13 arquivos da preparação, que não escreveu PNG e não chamou serviço/motor. Esse é um recibo histórico anterior à execução. Produção atual: **três operações nativas gratuitas, zero AI, US$0**, executadas pela root; nenhum serviço foi chamado pelo autor dos downloads/auditoria.

`download_receipt01.json` SHA `b7c91ed585137836016a09c49863dc3e7242cec7bb137ab7ec135ff97098a10a` registra30 downloads HTTP verbatim e seus URLs/hashes. `native_witness02.json` SHA `6f3392bd260cfd5d99ed45f9f847523dcc45324c20e7b998a91350c221881e8a` registra931 verificações, zero falhas: NPZ, paleta, máscaras alpha/contorno/madeira, pegas/arestas, hardware e fontes estáveis. A primeira serialização do recibo falhou por `numpy.uint8`; `audit_attempt01.json` preserva esse fato e `native_witness01.json` vazio não é um parecer válido. As pranchas válidas estão em `evidence02`.

A leitura autoral e seus limites constam de `AUTHOR_REVIEW01.md`; integridade não aprova os materiais. Ferro e lunar precisam especialmente do julgamento independente sobre diferença construtiva legível no tamanho real. Nenhuma expansão às outras direções ou integração dos tiers antes dos gates próprios.
