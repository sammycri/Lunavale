# BL-026 — Viagens semanais pela estrada

Na prévia E3, os moradores podem usar as mesmas estradas que o jogador. O controle de rotina calcula a sequência de portas e estradas, caminha até a borda pela malha de navegação e cruza somente quando o corpo toca a passagem. Na outra região, usa o ponto de chegada correspondente. Cada trecho é percorrido a pé, inclusive fora da região ativa.

## Agenda e serviços

| Morador | Dia seco no ciclo de sete dias | Estação e serviço durante a ausência |
| --- | --- | --- |
| Baltazar | Dia 6, das 09:30 até 14:00 | Sai do correio em Lunavale para conferir a caixa no Lago Sereno. O livro continua acessível na praça para aceitar a carta e registrar o carimbo. |
| Sol | Dia 5, das 09:00 até 14:15 | Sai do abrigo do Bosque, cruza Lunavale e para junto ao caminho do píer. A folha de campo continua acessível na mesa do abrigo. |

Os horários marcam a partida de ida e o início da volta. O tempo a pé depende da posição de partida. A chuva cancela a saída e mantém a rotina no interior. O diretório mostra a localização atual, o destino durante o deslocamento e onde consultar os dois serviços. O Diário passou a mostrar a localização e a atividade de quem recebe cada pedido aceito.

[Aproximação da borda](01_ultimo_trecho_da_estrada.png) · [Baltazar no lago](02_baltazar_na_caixa.png) · [Diretório e livro do correio](03_livro_como_alternativa.png) · [Correio no dia chuvoso](04_chuva_no_correio.png) · [Sol junto ao caminho do píer](01_sol_no_caminho_do_pier.png)

## Validação

| Ensaio | Cobertura |
| --- | --- |
| [Rota de Baltazar](baltazar_grafico.txt) e [reteste sem janela](baltazar_sem_janela.txt) | Porta e estradas de ida e volta, velocidade entre quadros, recarga próxima à borda e no lago, livro durante a viagem e dia 20 chuvoso |
| [Rota de Sol](sol_grafico.txt) | Duas fronteiras na ida e duas na volta, parada no lago, folha de campo disponível e retorno pela porta do abrigo |
| [Pedido de Mara](diario_mara.txt) | Aceitação voluntária, localização da destinatária no Diário, entrega presencial e recibo preservado |
| [Auditoria semanal](auditoria_semana.txt) | 5.712 avaliações de destino para os 24 moradores nos sete dias, nos dois estados de clima e em 17 horários. Conferência de colisão, área gravável e 29 interiores |
| [Feira](feira.txt), [simulação](simulacao.txt), [correio](correio.txt) e [Clóvis](clovis.txt) | Regressões das estações da praça, travessia de Davi, rota da carta e imobilidade antes do reparo |
| [História da E2](historia_e2.txt) | Nova história, aquisição das ferramentas, recompensas, entrada e retorno da Aurora pelo segundo piso |

O ensaio das viagens parte de Nova história em progresso separado. Avança o calendário e o relógio para isolar os turnos e usa o fluxo normal de caminhada, interação e recarga. Os casos estão em `tests/test_e3_exteriors.gd` com `-- --e3-preview --resident-post-route` e `--resident-survey-route`. Os complementos usam `--interior-audit` e `--mara`.

A revisão dos trajetos, pausas, lazer e encontros principais passou no [fechamento de BL-026](../e3_bl026_agendas01/README.md).
