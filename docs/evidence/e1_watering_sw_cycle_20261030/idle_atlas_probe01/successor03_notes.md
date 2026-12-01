# Resultado da sonda e sucessor sul03

Root executou o probe GPU01: 182 verificações, zero falhas, oito passagens com foco válido e fontes estáveis. Foram lidos os dados e os crops nativos, com recontagem independente de todos os pixels. A prancha `eight_literal_crops_nearest4x.png` contém apenas ampliações nearest dos oito crops54×54.

| Modo | Destino original K0 (106,185) | Destino original K11 (1171,405) |
|---|---:|---:|
| Normal standalone | 0 | 0 |
| K0, sourceRect X=0 | 0 | 0 |
| K11, sourceRect X=704 | 0 | 10 |
| K11 em memória, sourceRect X=0 | 0 | 0 |

Os números são diferenças RGBA contra o normal no mesmo destino, sem alinhamento, máscara ou ajuste. O modo original K11 também difere dez pixels ao comparar os dois destinos; os demais modos são idênticos entre destinos. A diferença coincide exatamente com a contraprova anterior: coluna13, linhas28..37. As seis regiões PNG K0/K11 são literalmente idênticas.

Isso isola o defeito observado à **interação do retângulo de origem X=704 com o segundo destino na rasterização GPU**. Origem diferente na arte, mudança de postura ou destino isoladamente não explicam o resultado. O mecanismo numérico interno do backend/UV não foi demonstrado por este ensaio e não recebe uma conclusão mais ampla.

A menor correção sustentada pela prova é reutilizar o retângulo K0 das seis camadas idênticas no último quadro S. `rig_cycle03/fixture.json` altera somente seis valores `frames[11].layers[i].rect[0]`, de704 para0. PNGs, paths, frame11, fase, corpo, ferramentas, pegas, registros, relógio e flags de água permanecem literais. A fonte02, a contraprova e W02 continuam intactos. Não há pintura, deduplicação de PNG, mudança de escala ou Core.

O sucessor `review_watering_south_west_cycles02.gd` mantém o ensaio de fonte anterior, muda somente o binding sul para03 e acrescenta regressões GPU: K0/K11 full54RGBA idênticos em S/W e endpoints S idênticos às duas referências standalone normais já capturadas. Não usa a imagem de referência para posicionar ou desenhar: ela é lida somente depois para comparação.

`successor03_handoff.json` congela a entrega. O preflight adicional passou116 verificações; isso ainda **não aprova o ciclo sul**. Root executará o novo ensaio nativo e outro agente revisará o retorno antes de liberar materiais. Não há publicação normal ou alteração oeste.
