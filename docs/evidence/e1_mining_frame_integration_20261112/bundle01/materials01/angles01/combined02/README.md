# Candidata conjunta com sul e oeste

Esta rodada preserva a [candidata com leste, sudoeste e visada](../combined01/README.md). Acrescenta o [alcance sul 1×1](../../../../south01/corridor02/README.md) e uma extensão oeste. As células, os recursos, os pontos dos pés e os 384 percursos coincidem com a rodada anterior.

O sul corrigiu 36 vãos nos quatro materiais. O oeste recuperou outros 24. Os primeiros testes oeste moviam só a ferramenta e as palmas. Em três das seis posições-base, essa abordagem deixava a segunda mão com menos de três pixels de ligação na vizinhança medida. O piloto reutiliza a opção curta do atlas de antebraços oeste, com a ferramenta rígida transladada em (−3, +2) px. A manga e as duas mãos vêm do atlas que já contém esse alcance. A amostragem a cada milissegundo encontrou um recorte autorado em todas as fases de recolhimento de 180 a 260 ms nos 24 casos. A correção só é testada após um vão no impacto, sobre as quatro superfícies 1×1 assinadas.

Das 4.132 posições autorizadas, 3.912 têm contato. Permanecem 84 vãos sudeste, 64 noroeste e 72 nordeste. As 4.072 posições fora dos casos corrigidos mantiveram seus resultados. [Recibo da matriz](native01/receipt01.json)

Quatro golpes oeste efetivos por teclado no ferro aplicaram o dano de cada nível, um débito de 4 e uma marca. A inicial e a de cobre deixaram 2 e 1 HP. Ferro e lunar esgotaram o depósito e entregaram um ferro e 8 XP. O golpe inicial também passou em janela, com nove imagens focadas. A prancha mostra a descida, o aço sobre o contorno e as mãos no cabo durante o início da recolha. [Prancha oeste](native01/oeste_2x.png)

Os 64 impactos leste de cobre 2×2 e o piso misto voltaram a passar. No piso misto foram 609 verificações, com os mesmos cinco resultados de dano ou vazio, as mesmas marcas e os mesmos estados de Save5. A campanha completa pertence à rodada conjunta anterior. O atlas de preparação nordeste dos [quatro materiais](../northeast_windup01/wrist_integration03/README.md) passou separadamente. Esta rodada segue na bancada a 60 Hz. As vistas restantes e as verificações conjuntas precedem a publicação normal.

[Registros brutos e fontes geradas](native01/native01.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01'
python -B "$work/combined02/run_combined_mining02.py" --godot $godot --output test-results/mina_conjunta02
python -B "$work/combined01/run_combined_large01.py" --godot $godot --joined-run test-results/mina_conjunta02 --output test-results/mina_conjunta02_grande --second-round
python -B "$work/west_small01/run_west_small01.py" --godot $godot --joined-run test-results/mina_conjunta --output test-results/mina_oeste_sonda
python -B "$work/combined02/run_west_capture01.py" --godot $godot --joined-run test-results/mina_conjunta02 --output test-results/mina_oeste_janela
python -B "$work/combined02/archive_combined_mining02.py" test-results/mina_conjunta02 test-results/mina_conjunta02_grande test-results/mina_oeste_sonda test-results/mina_oeste_janela test-results/mina_conjunta02_laudo
~~~
