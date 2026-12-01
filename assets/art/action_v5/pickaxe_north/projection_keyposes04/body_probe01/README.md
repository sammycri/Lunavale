# N04 — três corpos brutos: retidos pelo autor

O único job autorizado concluiu. Os três PNGs originais estão preservados em `raw_frames/00.png` (carga alta), `01.png` (ponte canônica) e `02.png` (drive). **Não recomendo ampliar este lote ou compor um ciclo a partir deles.** O resultado exige a revisão da coordenação; não há aceite artístico, temporal ou de integração.

- Job: `e42921fe-c1a0-4903-a28a-42b4018fd823`.
- Asset: `dd430627-05b3-57bd-9622-dde12a07d07b`.
- Uma submissão `animate_with_skeleton_v3`, três fontes 64×64, 2 gerações incluídas, US$ 0. Saldo real 843 → 841.
- Orçamento N04 separado: teto 2 incluídas; consumidas 2; restantes 0. Sem retry ou fallback pago.

`evidence/bodies_raw_1x.png` e `bodies_raw_4x.png` mostram o idle literal seguido dos três resultados sem alinhamento, recorte ou retoque. A linha comum representa y58 da fonte. `bodies_targets_*` acrescenta somente marcadores de diagnóstico para os punhos/tornozelos solicitados. As fontes não foram pintadas. Os recortes 12× são ampliações exatas para inspeção.

## Parecer artístico do autor

| Fonte | Insumo útil | Bloqueador ou limite |
|---|---|---|
| Carga alta | Cabelo/roupa reconhecíveis; inclinação à direita e braço elevado leem melhor que o torso congelado do N03. A mão livre esquerda tem pele no ponto solicitado (20,32). | A primária não está demonstrada como palma real na pegada: o ponto solicitado (46.298,24.638) está sobre roupa na composição. Uma palma legitimamente oculta não seria defeito por si só, mas este PNG integral não fornece a camada posterior que a comprove. Ombro/pescoço e pegada elevada precisam de autoria/revisão antes de integrar ferramenta. |
| Ponte canônica | Mudança de ombros é perceptível; identidade geral permanece de costas, sem rosto desenhado no verso. | Um volume marrom/ocre se projeta acima da cabeça e é cortado pelo canvas em y0 (x29..43). Não há cadeia inequívoca desse volume até as grips canônicas. Há pele exposta por volta de (33,30), abaixo das duas grips solicitadas. Não classifico esse volume como mão ou ferramenta aprovada; a anatomia/composição é ambígua. |
| Drive | Cabeça desce e o torso fica mais baixo; paleta e roupa pertencem à família. | A pose continua próxima de uma postura parada com braços escondidos; não mostra compressão/transferência de peso suficientemente forte para julgar um golpe pesado. Nenhuma palma em camada própria permite verificar os dois grips reais. Não basta que os guias estejam numericamente corretos. |

O contato inferior continua em y57, com os mesmos intervalos opacos x24..29 e x33..37 nos quatro PNGs; as botas foram redesenhadas, não são cópias byte a byte. Isso sustenta a posição nominal dos apoios, **não certifica** joelhos/quadril, continuidade temporal ou peso da ação. A fonte da ponte tem bbox `[20,0,46,58]`; sua truncagem superior é real. Todas as fontes têm alpha binário e um componente conectado por quatro vizinhos; conectividade não aprova anatomia.

As cores nos pixels de grips ocultos são apenas observações da composição. Não trato cabelo/roupa sobre um ponto como prova automática de mão ausente, nem como prova de uma mão real escondida. A oclusão precisa ser resolvida por fonte corporal/layers declarados e revisão visual; não por sockets inventados após a geração.

## Contrato enviado e rastreabilidade

`request.json` foi salvo antes da chamada. O primeiro esqueleto corresponde ao idle N literal (`source_idle_literal.png`, SHA `20923741079e80e1d69a9d812a8f7d96dc2fbf1491d954b529bdb0646d9352a6`). Não foi usada uma das poses antigas como referência. Os 18 labels exatos da API estão em `skeleton_derivation.json`: `ARM` é punho/mão e `LEG` é tornozelo; thorax/pelvis/soles do estudo anterior não foram enviados como labels substitutos. Nariz/olhos são inferidos no lado oculto com z/depth posteriores, nunca pixels de rosto visível. As poses solicitam mãos vazias e direção `north`, câmera `low top-down`.

`submission_state.json`, `submission_receipt.json`, `result_poll01.json`, os três arquivos de saldo e `ledger.json` preservam envio, ID e custo. `raw_download_manifest.json` guarda URLs e SHA256 dos bytes recebidos. `source_measurements.json` e `alpha_components.json` contêm medidas sem reposicionar as fontes. A seleção automática de cores quentes é somente auxílio de inspeção, pois inclui cabelo/cinto; não é detector de palmas.

## Próximo gate proposto, sem execução autorizada

Primeiro a coordenação deve decidir se aproveita a carga como referência de esforço e descarta a ponte/drive, ou muda a estratégia de autoria. Uma próxima proposta precisa tornar visíveis os braços/palmas reais em layers, mostrar esforço de joelhos/quadril/ombros e resolver o volume superior da ponte. Nenhum reparo, nova geração, novo orçamento ou ciclo foi iniciado. Não há justificativa para ampliar o lote somente por ter recebido três arquivos.

Não foram alterados N03/ciclo47, toolviews, trajetória, curva, clip normal, runtime, CoreAPI ou `project.godot`. Não houve GPU/Main, exportação, teste físico ou prova de contato. As projeções longa/intermediária continuam insumos estáticos aceitos anteriormente, sem aprovação de ponte entre vistas.
