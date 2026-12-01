# QA independente — estudo finito de precisão da enxada

Favorável ao recibo `precision02_02/report.json`, limitado às amostras descritas. Conferi a fonte do teste, os 360 grupos únicos — 15 poses × E/S/N × quatro tiers × alturas47/56 — e a soma de 901.176 preparações. Os 9.094.953 checks nativos registram zero falhas. Meu auditor dos agregados, índices e fontes passou 9.493 verificações.

Cada grupo contém todas as frações de 1/16 e sondas dos limites de arredondamento autorados com ±0,001, nas seis bases declaradas: zero, −1/−1 e quatro quadrantes em ±800/±688. As frações são finitas, sem duplicatas e dentro de [0,1). O número de preparações de cada grupo corresponde exatamente a seis bases × fraçõesX × fraçõesY. As sondas são escolhidas antes de observar o sucesso da preparação, sem mover uma pose recusada.

O limite de 2 px continua aplicado somente à ferramenta visível e à mão secundária ativa. Os máximos aplicáveis são aproximadamente **1,431 px na primária** e **1,482 px na secundária**. Valores diagnósticos de ferramentas ocultas ficam separados; não são pegas certificadas. O erro máximo da convenção de contato é1,91×10⁻⁶, o que verifica a convenção de direção/alcance, não contato visual real com o solo. Os erros de âncora ficam no orçamento analítico de arredondamento declarado.

As 17 imagens do perfil, 37 fontes históricas e todos os 69 hashes do recibo correspondem aos arquivos atuais; o catálogo normal foi restaurado. Entre os dois recibos de precisão, somente o teste mudou. A tentativa02_01 ficou retida antes de preparar poses, com três falhas de preflight. A comparação atual usa componentes numéricos e distingue o canvas de render64×64 das células-fonte96×112 de S/N, preservando seus recortes e pivôs.

Meu primeiro auditor comparou metadados serializados com igualdade decimal Python exata. Isso produziu falsos alertas por conversão Vector2float32 e arredondamento do JSON. A saída foi preservada. O irmão `qa_precision02_review02.json` usa a conversãofloat32 explícita e margens de serialização mínimas, sem alterar o limite de 2 px, as fontes ou os resultados nativos.

O recibo guarda máximos por grupo, não uma linha de cada preparação; não reproduzi o motor. Esta é uma malha finita em duas alturas e seis bases, sem prova universal de coordenadas, outras escalas, plataformas, desempenho, colisão, contato visual ou publicação. A altura56 é inspeção nativa; a jogabilidade permanece47. As outras cinco direções continuam ausentes.
