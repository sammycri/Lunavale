# BL-033 — Câmara Azul e chegada de Clóvis à oficina

No piso 8 da prévia E3, marcas azuis no chão levam da chegada até uma cápsula embutida na parede da ruína. O guardião mantém o compartimento fechado. Quando ele repousa, a cápsula revela Clóvis dormente e a placa o identifica como mediador. Examinar a placa permite soltar as travas. Depois o jogador caminha até a alavanca vizinha e levanta o berço pelo poço de serviço. A cena mostra a subida e deixa a cápsula vazia.

[Cápsula fechada](01_capsula_selada.png) · [Clóvis no berço](02_clovis_no_berco.png) · [Placa do mediador](03_placa_do_mediador.png) · [Berço em trânsito](04_berco_em_transito.png) · [Cápsula vazia](05_berco_vazio.png)

A oficina fica entre o Posto dos Mineiros e o guincho de Pedra Clara. A porta, o circuito do computador e a conclusão de **A câmara azul** ficam disponíveis após a transferência. O resgate registra o destino de Clóvis e deixa o reparo para a bancada, onde ele aguarda dormente. O elevador e a saída norte continuam disponíveis durante a investigação. Jogadores que já tinham vencido o guardião numa prévia anterior mantêm o acesso conquistado.

[Clóvis junto à bancada](06_clovis_na_oficina.png) · [Circuito disponível na fazenda](07_circuito_disponivel.png) · [Validação do reparo](../e3_bl024_clovis01/README.md)

## Geometria, progresso e testes

A [colocação](../../../scripts/aurora_blue_chamber.gd) preserva as células, o elenco original da dungeon, os dois portais e seus caminhos. A posição e as pistas usam a ocupação inicial do piso para manter a mesma configuração depois de minerar e recarregar na mesma expedição. A animação da subida é local à visita. A etapa concluída fica no progresso da campanha.

| Ensaio | Resultado |
| --- | --- |
| [Percurso gráfico](camara_em_jogo.txt) | Entrada pelo elevador, cápsula selada, tentativa antecipada de envio, leitura da placa, inspeção cancelada e nova tentativa, oficina bloqueada até o envio, recarga intermediária, guincho, inspeção após o envio, segunda recarga, chegada à oficina, recibo único do capítulo e retirada de um único circuito na Casa do Recomeço |
| [Layout V1](amostra_dos_layouts.txt) | 4.096 amostras do piso 8, com ponto de inspeção e alavanca separados por 64 px e acesso pelo caminho a partir da chegada |
| [Reparo na oficina](regressao_da_oficina.txt) | Acesso de um progresso com a vitória já registrada, lista de componentes, consumo, movimento, recarga e fala do despertar |
| [Descer a Aurora](regressao_da_descida.txt) e [retornos](regressao_das_saidas.txt) | Acesso aos 12 pisos, travas, elevador e escada norte |
| [Pedra Clara](regressao_pedra_clara.txt) e [fatia E2](regressao_e2.txt) | Deslocamento e entradas no exterior, história de abertura e retorno pelo segundo piso |

O [teste de integração](../../../tests/test_e3_exteriors.gd) usa `--e3-preview --blue-chamber` em progresso isolado. Ele prepara o oitavo capítulo e o piso 8 já alcançado. A vitória do guardião é aplicada depois de verificar que o objeto está trancado. O cenário, o guincho, as travas, a recarga, a entrada na oficina e o Diário usam os controles do jogo. A validação dos combates finais continua no BL-038.

A amostra usa o gerador V1 e sementes inteiras pela fórmula `amostra × 104729 − 15485863`, de 0 a 4.095. O BL-033 continua com as arenas dos três marcos, a aproximação do Núcleo e a variedade de recursos e perigos da Aurora.
