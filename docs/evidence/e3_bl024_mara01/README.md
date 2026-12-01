# Ateliê de Mara na prévia da E3

Oitavo lote do BL-024. Em `./tools/play.ps1 -E3Preview`, siga ao norte de Lunavale para Pedra Clara. O ateliê fica a leste do guincho, entre o pátio e a entrada da Aurora. A placa aponta a soleira da fachada com vitrine de cristais.

O ateliê tem uma bancada com disco de lapidação, um mostruário de duas amostras sobre feltro e piso de pedra violeta. A fissura é visível na peça da direita. O mostruário explica o interesse de Mara pelas quatro amostras. Depois da entrega de **Uma nota rachada**, a etiqueta conta o que ela descobriu. Mara atende e trabalha no ateliê, caminha até o pátio na pausa e volta à bancada quando chove. [Planta e rotina](../../../scripts/e3_mara_workshop.gd) · [Fachada e soleira](../../../assets/art/e3_pedra_clara/mara_workshop_front.geometry.json) · [Bancada](../../../assets/art/e3_pedra_clara/mara_lapidary_bench.source.json) · [Mostruário](../../../assets/art/e3_pedra_clara/mara_crystal_case.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Placa e porta ao lado do guincho e dos trilhos. |
| [Bancada](02_contorno_da_bancada.png) | O corredor traseiro é transitável, com oclusão pelos móveis. |
| [Mostruário](03_mostruario.png) | A pista antecede o aceite voluntário do pedido. |
| [Entrega](04_entrega.png) | Quatro cristais entregues, com 240 ouros de recompensa. |
| [Etiqueta](05_etiqueta.png) | A nova observação permanece no mostruário após recarregar. |
| [Chuva](06_lapidacao_na_chuva.png) | Mara chega à bancada pelo batente no horário da pausa. |

O ensaio partiu de Nova história e chegou a Pedra Clara a pé. Comprou um cobre por 24 ouros no comércio de Mara. Os quatro cristais da entrega foram preparados no progresso isolado para exercitar o pedido. Depois de recarregar no ateliê, o teste mediu a travessia de Mara, sua chegada ao pátio e o retorno físico na chuva do quarto dia. O reteste de Pedra Clara cobriu a rota pelo guincho, a entrada da Aurora e o retorno confirmado pela escadaria. [Teste com `--mara`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
