# Nona rodada conjunta da mineração

A candidata integrou pedra, cobre e ferro 1×1 ao norte, o alcance noroeste extremo do cobre 2×2, a manga longa sudeste e o impacto sul. As texturas são carregadas pelo resolvedor da cena de ensaio, com verificação dos pixels e do registro. O impacto usa o aço que toca dentro da célula congelada e preserva os pés.

| Amostra | Posições | Contatos recuperados | Vãos restantes |
| --- | ---: | ---: | ---: |
| Referência 30 Hz | 2.092 | 0 | 0 |
| Referência 60 Hz | 4.132 | 0 | 0 |
| Referência 144 Hz | 9.496 | 0 | 0 |
| Duas sementes 1×1 | 13.116 | 124 | 68 |
| Duas sementes 2×2 | 3.480 | 160 | 320 |

Nas duas sementes, as 160 novas marcas 2×2 foram 104 noroeste, 24 sudeste e 32 sul. A rodada preservou o ponto de todas as marcas anteriores, os 64 controles leste, os 16 W03 e as cinco tentativas no piso misto após Continuar. O piso misto passou em 737 verificações. A varredura conjunta cancela os golpes depois de medir a pose. Os golpes pagos e os controles de empunhadura estão nos laudos dos pilotos. [Recibo conjunto](native01/receipt01.json) · [Originais](native01/native01.zip)

O [piloto norte](../../../../north01/material_small01/README.md) confirmou os 124 golpes por teclado e 1.116 amostras sem sobreposição, dano ou marca antes do impacto. Nas 24 posturas distantes, a preparação curta resolve a sobreposição original. Quatro desses golpes também usam recortes de 1 px no preparo.

As frentes seguintes já têm provas focais. A faixa noroeste direita fechou os outros 56 vãos de cobre 2×2, e o sudeste 1×1 fechou 28. Esses lotes aguardam integração. [Noroeste 2×2](../../../../northwest01/large_right01/README.md) · [Sudeste 1×1](../../../../southeast01/corridors01/holdout_small01/README.md)

A [campanha da oitava rodada](../combined08/campaign01/receipt01.json) repetiu as 69 transações e as três melhorias nos 12 pisos. A campanha da nona rodada está em execução. A família permanece em bancada.

Para reproduzir, execute run_combined_mining09.py com a pasta de resultados da oitava rodada em --baseline. Use a varredura com --profile combined09 e o controle 2×2 com --round 09. O arquivador compara as três saídas com os relatórios da rodada anterior.
