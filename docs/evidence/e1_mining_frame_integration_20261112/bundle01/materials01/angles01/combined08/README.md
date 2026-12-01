# Oitava rodada conjunta da mineração

Esta candidata reuniu as três novas poses do cristal ao norte, os antebraços noroeste do cobre 2×2 e a manga curta sudeste do cobre 2×2. As seis novas texturas são verificadas pelo resolvedor da cena de ensaio. O conjunto preservou a célula selecionada, os pés e o ponto de cada marca anterior.

| Amostra | Posições | Contatos recuperados | Vãos restantes |
| --- | ---: | ---: | ---: |
| Referência 30 Hz | 2.092 | 0 | 0 |
| Referência 60 Hz | 4.132 | 0 | 0 |
| Referência 144 Hz | 9.496 | 0 | 0 |
| Duas sementes 1×1 | 13.116 | 24 | 192 |
| Duas sementes 2×2 | 3.480 | 128 | 480 |

Nas duas sementes, os 24 novos contatos 1×1 são de cristal norte. As 128 marcas 2×2 estão dentro da célula selecionada, com 104 no noroeste e 24 no sudeste. A varredura cancelou os golpes depois de medir a pose. Os 64 controles leste e os 16 W03 repetiram os resultados da sétima rodada. No piso misto após Continuar, as cinco tentativas e as poses das reservas coincidiram em 707 verificações. [Recibo](native01/receipt01.json) · [Originais](native01/native01.zip)

A [campanha da sétima rodada](../combined07/campaign01/receipt01.json) passou nos 18 capítulos. Os 12 pisos, 69 golpes, três compras e 13 registros de persistência coincidiram com a referência. A [campanha da oitava rodada](campaign01/receipt01.json) repetiu integralmente essas transações e preservou os registros de Salvar e Continuar.

A próxima integração tem três avanços validados em cópia privada. O [noroeste extremo](../../../../northwest01/large_extreme01/README.md) fechou 104 vãos em golpes pagos. A [manga longa sudeste](../../../../southeast01/corridors01/holdout_large01/long_cuff01/README.md) fechou os 24 vãos da vista, oito por vértice. O [piloto sul](../southern_fractional01/k2_only02/README.md) recuperou 32 marcas e passou em janela. A integração conjunta e a publicação seguem pendentes.

Para reproduzir, execute run_combined_mining08.py com a pasta de resultados da sétima rodada em --baseline. Use a varredura com --profile combined08 e o controle 2×2 com --round 08. O arquivador compara as três saídas com os relatórios da rodada anterior.
