# Viveiro de Verdelume na prévia da E3

Terceiro lote do BL-024, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, saia da praça pelo sul e atravesse a trilha oeste do Bosque dos Sussurros. Entre pela porta do viveiro. Flora alterna entre os canteiros, a bancada de mudas e as prateleiras. O arco do Santuário das Folhas continua na trilha a sudoeste da estufa.

O interior tem vidraças, piso de pedra, drenagem e três móveis criados para o viveiro. A bancada e a prateleira têm bases físicas e corredores para os pés. A porta liga o mesmo batente externo à chegada usada pelo jogador e por Flora. [Planta e horários](../../../scripts/e3_flora_conservatory.gd) · [Bancada](../../../assets/art/e3_verdelume/flora_potting_bench.source.json) · [Prateleira](../../../assets/art/e3_verdelume/flora_propagation_rack.source.json) · [Barril](../../../assets/art/e3_verdelume/flora_water_barrel.source.json)

| Captura | Verificação |
| --- | --- |
| [Exterior](01_exterior.png) | Chegada à fachada e orientação para o santuário. |
| [Estufa](02_estufa.png) | Vidraças, móveis, drenagem e estação de trabalho. |
| [Contorno da bancada](02a_contorno_da_bancada.png) | Passagem traseira e transparência quando o móvel encobre o jogador. |
| [Santuário](03_santuario.png) | Acesso real pela trilha e requisito de Clóvis preservado. |
| [Entrega das flores](04_entrega_das_flores.png) | Conclusão da missão opcional e registro de 160 ouros. |
| [Abrigo na chuva](05_abrigo_na_chuva.png) | Flora volta para a estufa no horário em que descansaria fora. |

O ensaio partiu de Nova história, mediu as travessias de Flora passo a passo, comprou uma semente de cenoura e aceitou voluntariamente **Cores de volta**. A recarga preservou a posição no viveiro, a compra, Flora e o estado do pedido. O jogador visitou o Santuário das Folhas, recolheu cinco flores em Verdelume e no Bosque e entregou a Flora. A conclusão consumiu os materiais e pagou 160 ouros uma vez. Para conferir o abrigo, o teste avançou três noites pelo calendário e verificou a travessia novamente com chuva. [Teste com `--flora`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

A coleta encontrou um erro da abertura sem equipamento. Pressionar Interagir agora aceita as mãos vazias para recursos soltos e baús. Minérios continuam exigindo picareta. A matriz de ferramentas verificou as interações com e sem alvo válido ou ferramenta equipada. [Regra](../../../scripts/tool_action_rules.gd) · [Matriz](../../../tests/test_tool_action_rules.gd) · [Regressões](regressoes.txt)
