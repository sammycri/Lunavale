# Evidências nativas preservadas

Os dois ZIPs conservam literalmente os arquivos originais, incluindo tentativas rejeitadas. Cada membro foi descompactado em memória e comparado por tamanho/SHA256 com a origem; não houve edição de imagens ou relatórios.

| Arquivo | Escopo | Conteúdo original |
| --- | --- | --- |
| [Isolado](isolated_runtime_all01.zip) e [recibo](isolated_runtime_all01.zip.receipt.json) | Preparação, testes focais, benchmarks, falhas73 e campanha80 aceita no checkout isolado | 492 arquivos, 77.032.448 bytes |
| [Normal](normal_runtime_all01.zip) e [recibo](normal_runtime_all01.zip.receipt.json) | Captura anterior e campanha canônica80 no projeto normal | 268 arquivos, 38.209.667 bytes |

Os caminhos dentro de cada ZIP são relativos a `res://test-results/e1_save5_20261029` do checkout indicado no recibo. Para a campanha atual, consultar `normal_release80_01/wrapper_report.json`, `normal_release80_01/suites/report01.json` e seus records/logs. As cópias geradas dos relatórios fixos ficam nos caminhos `new_copy` de cada record. Os relatórios globais retornam ao estado anterior e não representam necessariamente a campanha recém-executada.

Os hashes completos dos ZIPs e de cada membro estão nos recibos. O [arquivador](../../../../tools/archive_save5_evidence.py) recusa sobrescrever arquivos existentes. Os fontes aceitos são versionados com o projeto; as versões rejeitadas relevantes e o V4 anterior permanecem nos demais diretórios deste dossiê. Arquivar resultados não aprova arte, hardware ou E1.
