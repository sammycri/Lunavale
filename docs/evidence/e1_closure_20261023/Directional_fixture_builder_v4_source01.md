# Builder direcional v4 — revisão independente do delta

23/10/2026. **Delta revisado favoravelmente; nenhum bloqueador novo identificado.** Comparei `tools/build_mining_direction_fixture_v4.py` com o v3 congelado. O único novo comportamento é selecionar a revisão nativa1–99 para ler `tool01/sourceNN.png` e `tool01/receiptNN.json`, sem alterar os originais nem pressupor que uma tentativa recusada produziu source01.

SHA256 v3: `878f76550954478feb62711e4d1e772f790a6279b354f1877d658d8784db44ea`. SHA256 v4: `a00f75482e5a43faa1532a7e63c00efd68060a30946dc84f3b0e6f1525747bc9`.

O parâmetro tem default1 e o CLI restringe o inteiro ao intervalo inclusivo1–99. A função também rejeita tipo não inteiro, incluindo bool, e valor fora do intervalo antes de acessar a pasta. A interpolação decimal de dois dígitos não introduz um caminho livre. As direções permitidas, limite da pasta em `assets/art/action_v6`, PNG RGBA8 nativo200×56, recibo pinado ao SHA, cinco slots ordenados, crops e pegas literais, transparência, verificação de hash de cada corpo e proteção contra sobrescrever saídas continuam idênticos ao v3. O delta não altera corpos, equipamentos, giros, depth, segmentos, contato ou critérios artísticos.

Executei somente `--help` e a recusa `assets/art/action_v6/mining_northwest_projection01 up_left --source-revision0`. A ajuda apresentou o novo parâmetro corretamente. Revisão0 foi rejeitada pelo parser antes de build. As saídas `fixture_pending01.json` e `fixture_pending01_build_receipt.json` continuaram ausentes; source01 também permanece ausente, e source02 manteve SHA `b17b0e62732ba2e138b5cd5afb3bfb5c9d74a0b32354094112723287984b15ed`. Não executei build positivo, serviço, engine ou teste visual por este review.

O nome de saída do fixture permanece `fixture_pending01.json`: source-revision seleciona a fonte de entrada, não autoriza sobrescrever um fixture existente. A root deverá produzir o recibo02 no esquema exigido, conservando o witness detalhado e seu SHA. Esse recibo não transforma um endpoint factual em acerto de contato validado nem promove o estado pending. Este parecer libera somente o delta de seleção de fonte para a montagem experimental subsequente.
