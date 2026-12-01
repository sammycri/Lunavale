# Parada E/source1 — hipótese de apoio adjacente

21/10/2026. Seleção autoral em revisão, sem nova arte ou geração. A entrada é o dicionário completo do frame1 da corrida E. Após 35 ms, passa ao frame2 original, adjacente no ciclo nativo, e percorre a sequência específica E2 já aceita. A duração total proposta é 0,215 s. O ator deve continuar imóvel no mundo.

Isto testa se a pose1 consegue plantar o apoio seguinte sem uma nova passada ou escorregar, em vez de redesenhar uma transição que talvez já tenha os desenhos necessários. O compartilhamento só é válido depois de uma revisão temporal desta entrada e do controlador real: o aceite de E2 não é transferido automaticamente a E1. Se a combinação criar passo extra ou ruptura de apoio, será retida.

`candidate.json` fixa todos os dicionários e o hash do pai E2; não altera pixels, escala ou registro por quadro, não publica catálogo e não aumenta a cobertura3/64. A bancada derivada do piloto E4 usa Main real, fases explícitas e posição fracionária fixa. A primeira captura de180quadros/16fontes está preservada em `../../evidence/stop_east_pose1/`.

A revisão independente encontrou uma lacuna: o frame2 adjacente dura28,8ms e não aparece entre a entrada e o intermediário seguinte nos dois primeiros loops de30fps. A strip não resolve essa ausência temporal. O terceiro loop também conserva um erro de fronteira de `fposmod` da bancada; não equivale a falha do controlador, que não foi executado aqui. `retake02/` propõe manter original2 por40ms, preservando os35ms da entrada1 e os demais intervalos. Duração total0,2262s, mesmos bitmaps/transformações. Corrige a precisão do relógio somente na nova bancada; não reescreve esta tomada ou os scripts anteriores. Nova captura e revisão pendentes.
