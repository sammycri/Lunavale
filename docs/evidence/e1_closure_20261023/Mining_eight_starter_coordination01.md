# Oito pilotos iniciais de mineração — coordenação

23/10/2026. Oito direções receberam parecer independente favorável somente em Main focal/starter/60Hz, com quatro casos e352PNG por direção. O total de2.816PNG descreve essas oito coortes; não é uma matriz de quatro tiers nem uma aprovação conjunta.

| Vista | Parecer focal atual | Verificações registradas / falhas |
|---|---|---|
| N | [N Main01](../e1_tile_alignment_20261022/qa_N_Lunavale_Main01_review.json) | 3374 / 0 |
| S | [S Main02](../e1_tile_alignment_20261022/qa_S_Main02_review.json) | 3615 / 0 |
| SE | [SE Main02](../e1_tile_alignment_20261022/qa_SE_Main02_review.json) | 3826 / 0 |
| SW | [SW Main02](../e1_tile_alignment_20261022/qa_SW_Main02_review.json) | 3593 / 0 |
| NE | [NE Main02/review02](../e1_tile_alignment_20261022/qa_NE_Main02_review02.json) | 3708 / 0 |
| NW | [NW Main01](../e1_tile_alignment_20261022/qa_NW_Main01_review.json) | 3761 / 0 |
| E | [E Main01](../e1_tile_alignment_20261022/qa_E_Main01_review.json) | 3558 / 0 |
| W | [W Main01](../e1_tile_alignment_20261022/qa_W_Main01_review.json) | 3995 / 0 |

N3374 é a contagem nativa conferida pelo gate focal; as demais linhas informam contagens independentes. Não somar verificações de fonte, composição, capturas e revisores como se fossem casos distintos. Os pareceres preservam limites de contato/mãos ocultos, rig global e equipamentos. A fonte leste própria744523 foi conservada literalmente, sem recolor ou redesenho. Os outros ângulos usam projeções próprias por chave, mantendo corpo e equipamento separados.

NE review01 foi retido por uma faixa estreita da face. Review02 revê o critério conforme o contrato25: aço visivelmente contíguo à massa opaca é contato visual válido; a célula inteira governa o efeito. O histórico anterior não foi apagado e não se alegou um reparo de rig inexistente. Capturas interrompidas por foco também continuam retidas. O driver v2 espera foco antes de input e invalida após perda; o caminho limpo passou, sem alegação de causa externa identificada ou teste dirigido da nova interrupção.

## Sequência autorizada ainda aberta

1. [Bancada conjunta](starter_family_review01/PLAN.md): validar fonte, recortes/interface e ler os oito gestos em tamanho real/ampliado. A fonte passou por correção de repouso inicial determinístico antes da primeira captura.
2. [Master e tiers](Starter_family_tiers_plan01.md): aceitar identidade/volume/pegas entre vistas; reader/adapter versionado para os contratos novos, sem alterar o reader histórico ou fixtures congelados.
3. Produzir cobre/ferro/lunar com identidade de construção própria, começando pelas projeções E/S/N. Completar32combinações com os mesmos corpos e troca de equipamento.
4. Conferir rig, vazio/aproximação, alvos/tamanhos/material, taxas30/60/144Hz e transições nos escopos obrigatórios. Reuso de prova exige dados e comportamento idênticos, declarados.
5. Somente após família completa, publicar atomicamente com rollback e executar regressão afetada. BL-011.02/012.03 continuam dependentes; E1 aberta, E2 não iniciada.

O pointer normal `assets/art/action_v6/mining_publication.json` permanece `dc0eaa816b06d3cae50b14b24bf61a4e2ad78594cf62672f0a0d6f42c5a74033`. Nenhuma exportação foi feita. O [backlog único](../../21_backlog_producao.md) continua a autoridade dos cartões; este registro é evidência de coordenação.

## Captura conjunta e retenção posteriores

A [coorte01](starter_family_review01/GPU_capture01/root_receipt01.json) foi coletada com fonte03:73PNG,74fontes estáveis, foco73/73. A [QA independente](starter_family_review01/GPU_QA01/review01.json) passou2344verificações técnicas e leu todos73originais, mas reteve o master por `STARTER-VOLUME-001`: E aparenta outra picareta, maior/pesada, emK0–4 diante deW. A carga usa a mesma escala47/56 e giros de mesmo módulo; a diferença não se sustenta inteiramente como pitch. Paleta igual e os cinco pixels de cauda, isoladamente, não determinam o defeito. Projeções próprias E por chave devem harmonizar o equipamento sem refazer o corpo aprovado. Nova fonte/ciclo/MainE e repetição conjunta precedem tiers/reader. Focais e primeira coorte continuam preservados.

Revisão experimental acessível por `./tools/play.ps1 -MiningFamilyReview`, sem mundo/progresso, somente starters. O [probe do launcher](Family_review_launcher01.json) conferiu despacho/pins/exclusão de modos; não iniciou motor nem atesta controles manuais.
