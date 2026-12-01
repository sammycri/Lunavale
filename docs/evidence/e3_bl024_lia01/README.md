# Sala de observação de Lia na prévia da E3

Décimo lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e entre no Bosque dos Sussurros. A sala fica junto à trilha que leva ao Brejo Manso. Na primeira visita, Lia espera na clareira perto da figueira para emprestar a rede. Em dia de chuva, o ponto de encontro fica à frente da sala.

A sala tem uma mesa com esboços de asas, uma lupa e um suporte de plantas. O caderno registra as espécies capturadas e o número de observações. Depois da entrega de **Asas no caderno**, Lia acrescenta uma anotação, e as capturas continuam registradas. [Planta e rotina](../../../scripts/e3_lia_field_room.gd) · [Fachada](../../../assets/art/e3_bosque/lia_field_room_front.geometry.json) · [Mesa](../../../assets/art/e3_bosque/lia_observation_desk.source.json) · [Suporte de plantas](../../../assets/art/e3_bosque/lia_host_plant_stand.source.json)

| Captura | Verificação |
| --- | --- |
| [Empréstimo](01_emprestimo.png) | Primeira conversa na clareira e escolha para pegar a rede. |
| [Fachada](02_fachada.png) | Placa e porta conectadas à trilha leste. |
| [Interior](02b_sala.png) | Mesa, plantas e Lia no local de trabalho. |
| [Captura](03_captura.png) | Contato da rede com uma borboleta em voo natural. |
| [Entrega](04_entrega.png) | Conclusão do pedido e confirmação de 130 ouros. |
| [Registros](05_registros.png) | Espécies observadas e anotação após recarregar. |

Os dois ensaios começaram em Nova história. Pegaram a rede com Lia, aceitaram o pedido e capturaram três borboletas por entrada real, com os insetos na posição e no voo do jogo. Um ensaio entregou dentro e o outro entregou na trilha. A entrega consumiu as três borboletas da mochila e preservou os registros por espécie. A variante externa avançou três dias, observou Lia atravessar a porta na chuva e seguiu até a mesa. A rota anterior do Bosque e a abertura da campanha foram repetidas. [Teste com `--lia` e variante `--outdoor-delivery`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
