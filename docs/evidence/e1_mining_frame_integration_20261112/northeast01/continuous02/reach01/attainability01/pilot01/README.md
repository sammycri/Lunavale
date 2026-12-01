# Piloto de impacto nos apoios nordeste adicionais

Os 88 pontos alcançáveis na reserva ore:1:1:false:7 foram reparados em duas rodadas na célula (17, 3). Primeiro, quatro recortes alinharam as mãos sem alterar a posição do cabo nem o giro dos 72 casos que já tinham contato pela borda. Depois, dois recortes acompanharam o giro de 30° nos 16 casos que tocavam por vértice com 28°. A segunda rodada manteve a origem do cabo. O gesto mais curto recuperado usa 22° e zero translação. [Classificação por teclado](../README.md) · [Comparação dos seis recortes](nordeste_apoios_adicionais_2x.png)

| Rodada | Acertos recuperados | Situações mantidas |
|---|---:|---|
| Recortes de mão | 72 | 16 vértices sem marca e 18 passadas bloqueadas |
| Recortes de mão e giro de 30° | 88 | 18 passadas bloqueadas |
| Controle da rota anterior | 0 novos | 77 contatos anteriores, seis alcances existentes e 52 gestos livres |

As duas rodadas passaram nas quatro picaretas. Cada uma conferiu ambas as mãos no K2 e nas poses K3 a 30, 60 e 144 Hz. O atlas de recolhimento anexou 29 recortes e conservou os 19 anteriores nos mesmos lugares. A verificação offline passou por 4.632 fases, incluindo limites de arredondamento. Em oito replays por teclado, cada golpe gastou 4 de energia uma vez e marcou o mesmo pixel da preparação. A inicial deixou a reserva com 1 HP. As melhorias quebraram a reserva e concederam um cobre e 8 XP. A rota anterior passou novamente nos quatro níveis. [Recibo nativo](native_attainability_pilot01.json) · [Relatórios e fontes](native_attainability_pilot01.zip)

## Captura em jogo

Quatro capturas por teclado registraram 128 quadros com foco. O apoio curto 43 marcou (561; 103,5) e o apoio 0 a +30° marcou (561,5; 103). Na inicial a rocha continuou visível. Na lunar a rocha quebrou, o aço voltou à profundidade −10 no mesmo K2 e a fonte do material continuou resolvendo. A primeira tentativa lunar expôs um erro de ordem das camadas. A troca do atlas passou a identificar o corpo pelo tipo do comando, pois o índice do aço muda quando a rocha quebra. As quatro capturas foram repetidas com esse ajuste. [Quadros de preparação, impacto e recolhimento](capture01/nordeste_focal_2x.png) · [Sequência animada](capture01/nordeste_focal_2x.gif) · [Recibo dos 128 quadros](capture01/native_capture01.json)

## Integração candidata

O arquivo de revisão preserva 24 PNGs originais das quatro rodadas, com as imagens de preparação, K2 e K3 que compõem a prancha. [Originais selecionados](capture01/originais_selecionados01.zip)

O leitor consulta os novos recortes apenas após a célula admitida ser congelada e o ensaio anterior ficar sem testemunha. Conserva a precedência da pose base e dos seis alcances anteriores. Reutiliza a geometria assinada do cobre autoral 2×2, o K2 a +10 e os mesmos dois encaixes do cabo. A nova opção exige o recorte correspondente às duas palmas e uma borda ou sobreposição na célula selecionada. O recolhimento continua no mesmo leitor e usa o atlas ampliado. As duas etapas foram isoladas por uma configuração do ensaio. A integração conjunta pode usar ambas sem essa configuração. [Fonte do leitor privado](northeast_attainability_pilot01.gd.txt) · [Transformação do projeto isolado](run_attainability_pilot01.py) · [Tabela de posições e pinos](attainability_pilot01.json)

Os arquivos carregados pela candidata são os [recortes de mão](attainability_grips01.png), os [recortes do giro de 30°](attainability_vertex_only01.png) e o [atlas de recolhimento](attainability_recovery01.png). A instalação conjunta repetiu os 88 apoios, os 18 bloqueios e a rota anterior de 135 posições em cada um dos quatro níveis. Os resultados coincidiram com a bancada independente. O verificador também confirmou a fonte e a região do aço no K2 após a quebra da reserva. [Recibo da integração](integration01/native_integrated_ne01.json) · [Relatórios e fontes](integration01/native_integrated_ne01.zip)

## Reprodução

Use o Godot console e saídas novas. O executor focal reserva a janela apenas com a opção gpu e deve ser coordenado com os outros ensaios.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/attainability01/pilot01'
python -B "$work/build_attainability_pilot01.py"
python -B "$work/run_attainability_pilot01.py" --godot $godot --output test-results/e1_ne_106_pilot_review01 --tiers starter copper iron lunar
python -B "$work/run_attainability_pilot01.py" --godot $godot --output test-results/e1_ne_106_pilot_regression_review01 --mode regression --tiers starter copper iron lunar
python -B "$work/archive_attainability_pilot01.py" test-results/e1_ne_106_pilot_review01 test-results/e1_ne_106_pilot_regression_review01
python -B "$work/run_capture_ne_attainability01.py" --godot $godot --output test-results/e1_ne_106_focal_review01 --case short --tier starter
~~~

O executor focal aceita short para o apoio 43 ou vertex para o apoio 0, com a inicial e a lunar. O modo sem janela valida a chegada e a transação. A captura gráfica registra preparação, K2 e recolhimento K3 consecutivos.
