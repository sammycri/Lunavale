# Apiário de Verdelume na prévia da E3

Décimo sétimo lote do BL-024. Abra `./tools/play.ps1 -E3Preview` e entre em Verdelume pelo Bosque dos Sussurros. O galpão fica ao norte da trilha central. A placa aponta para a porta, e as colmeias ficam do lado leste.

Caio usa a bancada de quadros de mel e sai para conferir as colmeias. Inês separa sementes na mesa ao lado e procura vagens na clareira. Os dois retornam ao galpão quando chove. Na triagem, o jogador pode examinar os lotes verde e seco e registrar o lote maduro. [Planta e rotinas](../../../scripts/e3_verdelume_apiary.gd) · [Fachada](../../../assets/art/e3_verdelume/verdelume_apiary_front.geometry.json) · [Colmeias](../../../assets/art/e3_verdelume/verdelume_beehives.geometry.json) · [Bancada de Caio](../../../assets/art/e3_verdelume/caio_honeycomb_bench.source.json) · [Mesa de Inês](../../../assets/art/e3_verdelume/ines_seed_sorter.source.json)

O caderno de Caio aponta as margens com vaga-lumes no Brejo Manso e no Lago Sereno depois das 18h. A rede vem de Lia no Bosque. O jogador aceita **Luz entre os juncos** na conversa com Caio, captura três exemplares com a rede e faz a entrega para receber 200 ouros. O caderno registra a observação da aula após a entrega e as espécies continuam na coleção.

| Captura | Verificação |
| --- | --- |
| [Apiário](01_apiario.png) | Trilha, fachada, placa e estrado das colmeias. |
| [Estações](02_estacoes.png) | Caio e Inês ocupam estações próprias. |
| [Triagem](03_triagem.png) | O registro aparece depois da escolha do lote maduro. |
| [Vaga-lume](04_vaga_lume.png) | Captura com a rede no mapa de origem. |
| [Entrega](05_entrega.png) | A conclusão e os 200 ouros aparecem na entrega. |
| [Retorno na chuva](06_regresso_na_chuva.png) | Caio e Inês voltam pelo batente e ocupam as estações. |

O ensaio começou em Nova história. As capturas vieram de insetos já presentes no mundo. O relógio do teste isolou os horários do pedido, da coleta e das rotinas. A chuva veio do quarto dia do calendário. [Teste com `--apiary`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
