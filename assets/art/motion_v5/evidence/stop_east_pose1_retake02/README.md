# E/source1 — bancada temporal02

180quadros/6s/30fps,16fontes congeladas e estáveis. `review.mp4`, `strip_1x.png`, `seam_25_36_1x.png`, `result.json` e `snapshot_report.json` preservam a captura; diretório anterior E1 permanece intacto.

Somente a pose original2 recebeu duração maior,40ms, para aparecer entre a entrada original1 e o trecho E2. Os35ms da entrada e demais intervalos foram conservados; total0,2262s. Relógio da bancada arredonda a1µs antes dos cortes de loop para evitar a ambiguidade anterior de `fposmod`. Fontes/transformações não mudaram; Main e controlador não foram alterados.

A fase vem da bancada em posição fracionária fixa; não é soltura por input. Aguarda revisão independente da ligação temporal, seguida de controlador real se favorável. Não aumenta cobertura3/64 nem publica arte parcial.
