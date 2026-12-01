# BL-026 — Ciclo de vida e encontros na prévia E3

O elenco tem estações distintas para casa, trabalho, pausa e lazer em um dia seco. A maior parte das rotinas fica no próprio distrito. Janelas escalonadas acrescentam pausas no píer e na taverna, lazer nas varandas, e uma partida de cartas entre Otávio e Rui na pensão. A chuva mantém os moradores nas rotinas cobertas dos seus perfis. Feira, patrulha da história e viagens semanais podem prevalecer sobre o cotidiano. Clóvis permanece imóvel antes do reparo e, depois de acordar, volta à bancada para recarregar à noite.

A simulação da E3 começa na fazenda assim que o jogador entra na jornada. Davi sai da bancada, atravessa a porta e chega ao Remanso mesmo se o jogador ficar na fazenda. Salvar e continuar enquanto ele caminha recompõe o trecho a partir dos pés gravados.

Durante a investigação, Rony patrulha os rastros de manhã em dia seco. Na chuva, o Diário indica seu abrigo e a conversa ali entrega a pista que abre a Aurora. O Diário também acompanha Iara entre a margem, a casa e a banca. Na chuva, é possível ouvir o relato dela e receber a vara na banca. Lia conserva o encontro na clareira pela manhã, oferece a rede também durante sua rotina na sala e volta para o quarto à noite. O livro de Baltazar e a folha de Sol continuam disponíveis enquanto os dois viajam. [Viagens e alternativas de atendimento](../e3_bl026_estradas01/README.md)

[Otávio e Rui na pensão](cartas_na_pensao.png) · [Diário de Rony na chuva](06_diario_na_chuva.png) · [Pista no abrigo](07_pista_no_abrigo.png)

## Verificação

| Ensaio | Cobertura |
| --- | --- |
| [Ciclo diário](ciclo_dos_24.txt) | 96 estações distintas e caminháveis, quatro trechos por morador no ciclo seco e verificação de ida e saída nas 29 janelas acrescentadas |
| [Auditoria semanal](auditoria_semanal.txt) | 5.712 avaliações de destino em sete dias, com e sem chuva, e teste de portas em 29 interiores |
| [Rotinas da fazenda](rotinas_vistas_da_fazenda.txt) | Partida, gravação e recarga em trânsito, chegada de Davi antes da primeira visita ao Brejo |
| [Cartas e pensão](pensao_grafico.txt) | Caminhada de dois locais de trabalho até a pensão, estações distintas, imagem das cartas, recarga no fim do turno e saída pela manhã |
| [Rony](encontro_rony.txt), [Iara](encontro_iara.txt) e [Lia](emprestimo_no_bosque.txt) | Objetivos do Diário, conversa na chuva e empréstimo iniciado por escolha |
| [Clóvis](clovis_reparo.txt), [feira](feira.txt), [Baltazar](baltazar.txt) e [Sol](sol.txt) | Imobilidade antes do reparo, feira em dia seco, viagens e retomada de agenda |
| [História da E2](historia_e2.txt) | Abertura em Nova história, ferramentas, colheita, pistas, Aurora e volta pelo segundo piso |

Os ensaios usam `tests/test_e3_exteriors.gd` na prévia `--e3-preview`, em progresso isolado. As seleções são `--resident-downtime`, `--interior-audit`, `--resident-farm`, `--boarding --card-table`, `--rony --rainy-patrol` e `--iara-rain-meeting`. Os casos chuvosos avançam o calendário pelo mecanismo de sono e preparam o capítulo anterior para isolar o encontro. A checagem do ciclo seco usa o deslocamento do jogo com os horários amostrados por morador.
