# Banca de Iara na prévia da E3

Primeiro lote do BL-024, integrado em 23/11/2026. Em `./tools/play.ps1 -E3Preview`, saia da praça pelo leste e siga a placa da banca em Lago Sereno. Caminhe pela porta azul. Iara alterna entre a margem, a bancada e o píer e trabalha protegida na banca em dias de chuva.

O ponto de passagem foi derivado do batente desenhado na fachada e libera o espaço necessário para os pés. O móvel de trabalho tem o caderno de Iara, linha e boia. O expositor guarda as varas e a rede. A carta do lago na parede marca pontos de observação. A bancada e o expositor têm bases próprias, com acesso e profundidade definidos na planta. [Planta, mobiliário e horários](../../../scripts/e3_iara_shop.gd) · [Fonte da bancada](../../../assets/art/e3_lago_sereno/iara_workbench.source.json) · [Fonte do expositor](../../../assets/art/e3_lago_sereno/iara_tackle_rack.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Porta azul, estrada da margem e Iara no exterior. |
| [Interior](02_interior.png) | Estação de trabalho, móveis e passagem desde a soleira. |
| [Atendimento](03_atendimento.png) | Comércio da própria Iara acessado pela conversa dentro da banca. |
| [Retorno à margem](04_volta_na_chuva.png) | Chegada diante da fachada e abrigo na chuva. |

O ensaio partiu de Nova história. Iara caminhou até a porta nos dois sentidos. A cada passo, o teste aferiu o deslocamento e verificou a chegada pareada na travessia. O jogador entrou a pé, contornou a bancada, confirmou a pista e recebeu a vara. A compra consumiu 80 ouros e acrescentou um peixe do vale sem registrar uma espécie como descoberta. A recarga manteve o jogador e Iara na banca e preservou a compra e o equipamento. O teste ajustou as horas para observar os horários de trabalho e avançou três noites pelo calendário normal de jogo para conferir a chuva. [Teste com `--shop`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

A abertura até o retorno da Aurora passou nas prévias E2 e E3. Também passaram a pesca no Lago, as quatro estradas da praça e as rotinas de Célia e Bento. A loja de sementes na praça foi integrada no segundo lote do BL-024. [Regressões](regressoes.txt) · [Loja de Nilo](../e3_bl024_nilo01/README.md)
