# Depósito de Rui na prévia da E3

Décimo quinto lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e siga de Lunavale para Pedra Clara. A placa da estrada aponta para o pátio a leste, entre a estrada sul e a pedreira. A porta larga leva ao depósito. As duas amostras da pedreira conservam suas células. [Planta e rotinas](../../../scripts/e3_rui_depot.gd) · [Fachada](../../../assets/art/e3_pedra_clara/rui_freight_depot.geometry.json) · [Bancada](../../../assets/art/e3_pedra_clara/rui_dispatch_table.source.json) · [Estrado com caixas](../../../assets/art/e3_pedra_clara/rui_seed_crate_pallet.source.json)

Rui confere etiquetas na bancada e percorre a estrada em tempo seco. O livro de fretes indica a caixa com faixa azul. Para aceitar, vá ao estrado e escolha levar a caixa. O Diário registra o frete em **Meus pedidos**. Siga a estrada sul até Lunavale e deixe a caixa no balcão de recebimento da loja de Nilo, a leste da praça. O balcão confirma a entrega e paga 85 ouros uma vez, inclusive quando Nilo está fora. [Recebimento da loja](../../../scripts/e3_nilo_shop.gd)

| Captura | Verificação |
| --- | --- |
| [Pátio](01_patio.png) | Estrada, fachada, placa e reservas de cobre e pedra. |
| [Depósito](02_bancada.png) | Rui na bancada, estrado de carga e passagem interna. |
| [Carga em trânsito](03_carga_em_transito.png) | O livro reconhece a carga depois de salvar e recarregar. |
| [Estrada](04_estrada.png) | Rui alcança o ponto de inspeção a pé. |
| [Entrega](05_entrega.png) | Balcão de Nilo registra a caixa e o aviso confirma 85 ouros. |
| [Chuva](06_deposito_na_chuva.png) | Rui volta pela porta e chega à bancada. |

O ensaio começou em Nova história e visitou o recebimento ainda sem carga. Depois conferiu o aceite, o Diário, a saída pelo batente e a travessia entre as regiões. A entrega e o pagamento persistiram após recarregar, junto com o mesmo capítulo. O teste ajustou o relógio e usou a chuva do quarto dia do calendário. [Teste com `--rui`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
