# Abrigo cartográfico de Sol na prévia da E3

Décimo nono lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e siga de Lunavale para o Bosque dos Sussurros. A oeste da figueira, tome o ramal sul e siga a placa até a porta. Sol usa a mesa de mapas e o secador de papel. Em tempo seco, percorre o caminho até a encruzilhada. Em dia de chuva, trabalha no abrigo. [Planta e rotinas](../../../scripts/e3_sol_shelter.gd) · [Fachada](../../../assets/art/e3_bosque/sol_cartography_front.geometry.json) · [Mesa](../../../assets/art/e3_bosque/sol_cartography_desk.source.json) · [Secador de papel](../../../assets/art/e3_bosque/sol_drying_rack.source.json)

Escolha levar a folha de campo na mesa. No Bosque, interaja com os dois marcos de pedra com traço verde, um junto à figueira e outro no ramal oeste. Volte à mesa e escolha atualizar a legenda. Ela aparece no mapa regional e continua disponível ao carregar a partida.

| Captura | Verificação |
| --- | --- |
| [Abrigo](01_abrigo.png) | Fachada e placa no fim do ramal. |
| [Cartografia](02_cartografia.png) | Sol à mesa e passagem entre os móveis. |
| [Marco](03_marco.png) | A leitura de uma pedra registra sua direção. |
| [Legenda](04_legenda.png) | O mapa do Bosque mostra a carta revisada. |
| [Chuva](05_retorno_na_chuva.png) | Sol volta pela porta e alcança a mesa. |

O ensaio começou em Nova história, conferiu um marco antes de levar a folha, registrou os dois após o aceite e recarregou a carta revisada pelo título. O capítulo ficou no mesmo ponto. O relógio foi ajustado para comparar as rotinas e a chuva veio do quarto dia do calendário. [Teste com `--sol`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
