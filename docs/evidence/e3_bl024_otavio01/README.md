# Posto dos Mineiros de Pedra Clara na prévia da E3

Quarto lote do BL-024, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, saia pelo norte de Lunavale e siga a placa do posto a oeste do guincho. A porta dá acesso à mesa de mapas, ao suporte de lanternas e cordas e à cama para descanso de turno. Otávio percorre o pátio, a estação e os trilhos.

As bases da mesa e da estante deixam corredores para o jogador e o morador. O **Livro da Aurora** indica a rota pelo guincho, a condição de acesso, a escadaria na parede norte e os pisos atendidos pelo elevador. Depois da entrega de **Corrimão primeiro**, a passagem junto ao posto ganha um corrimão sobre a drenagem. A instalação usa o estado da missão salvo e também entra na geometria de circulação dos moradores. [Planta, horários e corrimão](../../../scripts/e3_otavio_station.gd) · [Mesa](../../../assets/art/e3_pedra_clara/otavio_survey_desk.source.json) · [Estante](../../../assets/art/e3_pedra_clara/otavio_gear_rack.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Placa, soleira e caminho de trabalho. |
| [Posto](02_posto.png) | Mesa, estante e acesso ao Livro da Aurora. |
| [Livro com a Aurora fechada](03_livro_fechada.png) | Pista de Rony em Brejo Manso e informações sobre o elevador. |
| [Entrega](04_conclusao.png) | Conclusão explícita e recompensa de 160 ouros. |
| [Corrimão instalado](05_corrimao_instalado.png) | Mudança na passagem após a entrega. |
| [Livro com a Aurora aberta](07_livro_aurora_aberta.png) | Estado atualizado após a conversa com Rony e a volta da mina. |

O ensaio do posto começou em Nova história e verificou as travessias físicas de Otávio nos dois sentidos. O jogador consultou o livro e aceitou o pedido, salvou e recarregou dentro da estação, recolheu doze madeiras no mundo e voltou para entregar. A recarga após a entrega preservou o corrimão e o recibo de recompensa. A variante sem janela entregou a madeira no pátio e conferiu a instalação imediata e a colisão nas rotas dos moradores. O relógio foi ajustado em pontos do ensaio para observar as mudanças de turno. [Teste com `--otavio` e `--outdoor-handover`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

A rota de Pedra Clara voltou a confirmar a entrada fechada, a conversa com Rony, a incursão e a saída pela escada. Ao retornar, abriu o livro com o estado atualizado. Também passaram o viveiro, a abertura até o retorno da Aurora e as rotinas de Célia e Bento na E2. [Rota gráfica da Aurora](validacao_aurora.txt) · [Regressões](regressoes.txt)
