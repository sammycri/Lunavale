# Pensão dos Trabalhadores na prévia da E3

Décimo sexto lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e vá a Pedra Clara. Siga a placa para oeste na estrada sul, perto da saída para Lunavale. A fachada tem telhado terracota, soleira de pedra e porta azul.

Rui sai do depósito e Otávio sai do Posto dos Mineiros perto do fim do turno. Cada um cruza a estrada e passa pela porta da pensão. Ao amanhecer, Rui volta ao depósito e Otávio retoma a inspeção do pátio. A mesa marca o ponto de convívio e a cama a sudoeste é a de hóspedes. Escolher **Descansar até amanhã** usa o calendário existente, recupera vida e energia e salva na pensão. [Planta e pontos de rotina](../../../scripts/e3_quarry_boarding_house.gd) · [Fachada](../../../assets/art/e3_pedra_clara/quarry_boarding_front.geometry.json) · [Mesa](../../../assets/art/e3_pedra_clara/quarry_boarding_table.source.json) · [Camas](../../../assets/art/e3_pedra_clara/quarry_boarding_bed.source.json)

| Captura | Verificação |
| --- | --- |
| [Pensão](01_pensao.png) | Fachada e trilha na estrada sul de Pedra Clara. |
| [Fim do turno](02_fim_do_turno.png) | Os dois trabalhadores chegaram ao lado de suas camas. |
| [Cama de hóspedes](03_cama_de_hospedes.png) | O jogador escolhe descansar ou ficar no mesmo dia. |
| [Amanhecer](04_amanhecer.png) | O jogador permanece na pensão e os moradores retomam a rotina. |
| [Saída](05_saida.png) | A porta devolve o jogador à fachada em Pedra Clara. |

O teste percorreu a rota desde Nova história. Verificou os apoios dos móveis, as travessias na saída de cada trabalho e na entrada da pensão, a posição dos moradores ao carregar, a opção de cancelar o descanso e o salvamento automático da data nova. O relógio foi ajustado para observar o fim do turno. O novo dia veio da interação normal com a cama. [Teste com `--boarding`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
