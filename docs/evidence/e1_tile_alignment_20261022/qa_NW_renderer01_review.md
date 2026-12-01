# NW — composição GPU e precisão da candidata01

A montagem NW fica **favorável para capturar os ciclos reais no Main**. Vi as quatro pranchas NW inteiras: cinco chaves em 56/47 px, quatro tiers, 40 composições. Ampliei literalmente a 6× os oito quadros críticos K2/K3 de 47 px, mantendo os limites completos de corpo e ferramenta.

A palma/cuff visível segura o cabo separado. Cabeçote e cauda curta ficam legíveis sem cobrir o rosto; a ordem de corpo, ferramenta e mão permanece coerente. Pescoço/ombro, cintura, bolsa comprimida e apoio não mostram novo corte, gancho ou deslocamento nas poses montadas. A mão distante continua inativa/oculta. A mudança entre contato e assentamento é distinta, mas a leitura de peso e ritmo ainda depende da sequência real.

A auditoria externa passou **1.863 verificações, zero falhas**: 32 PNGs/copias idênticos aos originais, 320 registros de poses, 59 vínculos de fontes estáveis/atuais e os recortes ampliados exatos. Este renderer histórico não registra SHA pré-encoder; não inventei essa prova.

O corpus nativo de precisão passou 256.986 verificações, 256.984 preparações e 160 grupos. Máximos registrados: primária: 1,461084 px; secundária ativa: 1,888699 px, abaixo do limite original de 2 px. Os dados cobrem a grade 16×16, limiares de arredondamento e origens listadas a 47/56, sem provar todos os pontos possíveis ou desempenho. Pegas ocultas/inativas não se tornam aprovadas por esses números.

O perfil `6f953c…47a6` também passou uma auditoria independente de 316 verificações: 50 PNGs com SHA bruto e RGBA canônico reais, sete vistas completas literais, NW 0/1/4, 64 definições de equipamento, datasets, geometria e relógio 140/475 preservados. Todos os oito conjuntos possuem cinco corpos-base e compostos distintos. Comparei oito PNGs históricos E/W disponíveis: byte a byte iguais. Para as outras cinco vistas usei igualdade completa das fontes/metadados; não alego uma comparação de 20 PNGs antigos que não estavam disponíveis.

Foi preservada a ocorrência de orquestração: o regex do wrapper confundiu `0 failures` com falha, após precisão/importação válidas, antes de lançar o renderer. Não houve repetição da precisão ou ocultação de falha nativa. O renderer executou uma vez; recibo vinculado no JSON.

Esta galeria não tem minério nem movimento contínuo. Não aprova contato, faísca, relógio perceptivo, retorno ao idle ou ciclo. O próximo gate precisa das capturas Main por material/footprint e controle normal, com primeiro efeito, dois ciclos e fronteiras temporais. Publicação e regressão permanecem separadas; nenhum ponteiro, motor ou fonte foi alterado por esta revisão.
