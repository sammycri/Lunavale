# Candidata conjunta com sudeste, preparação nordeste e noroeste

A terceira rodada acrescenta à [candidata anterior](../combined02/README.md) o [impacto sudeste](../../../../southeast01/corridors01/README.md) e o [atlas de preparação nordeste](../northeast_windup01/wrist_integration03/README.md). A quarta acrescenta o [impacto noroeste](../../../../northwest01/corridor01/README.md). O controlador de ensaio usa o mesmo seletor, colisão, relógio e Save5. O atlas nordeste é carregado como textura importada e passa a verificação do arquivo e dos pixels antes de configurar a família.

A comparação repetiu 384 caminhadas e 4.132 posições autorizadas. A terceira rodada recuperou 84 impactos sudeste. A quarta recuperou 64 impactos noroeste. A preparação nordeste eliminou a sobreposição em 156 posições, com pelo menos três pixels de pele no entorno de cada pega medida, sola fixa e a mesma pose de impacto. Os 72 vãos restantes da matriz estão no impacto nordeste. [Recibo](native01/receipt01.json)

No noroeste, a aresta da picareta toca dentro da célula congelada e sustenta o ponto até o início do recolhimento. Em 20 amostras, o ponto de referência da outra ponta fica na célula vizinha. As alternativas que colocavam essa referência dentro da célula penetravam visualmente na pedra durante a volta ou prejudicavam a empunhadura. O registro preserva a marca do contato que aconteceu na aresta, sem escolher outro alvo. Os 16 controles de cobre 2×2 preservaram o alcance W03 e a marca original.

Em janela, a inicial acertou o cobre na faixa central sudeste, o ferro na faixa sudeste +7 e o ferro na faixa noroeste −7. Cada golpe cobrou 4 de energia e aplicou um dano e uma marca. As 33 imagens com foco registram a preparação, o impacto e a recolha nas três posições. [Prancha 2×](native01/sudeste_noroeste_2x.png)

A campanha da terceira rodada percorreu os 12 pisos e 18 capítulos. As 69 transações, o ponto dos pés, a célula, as marcas, as três melhorias e a recarga coincidem com o percurso de referência. Na quarta rodada, os 64 impactos de cobre 2×2 e o ensaio de piso misto repetiram as cinco tentativas e os mesmos estados de Save5. A quarta rodada ainda precisa da campanha e da matriz por taxa após o impacto nordeste. Os percursos de caminhada desta prova se limitam à seed 81427 e a três faixas. As novas sementes e frações continuam em ensaio.

[Fontes materializadas, registros e imagens originais](native01/native01.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01'
python -B "$work/combined03/run_combined_mining03.py" --godot $godot --output test-results/mina_conjunta03
python -B "$work/combined04/run_combined_mining04.py" --godot $godot --joined-run test-results/mina_conjunta03 --output test-results/mina_conjunta04 --only stone copper iron crystal nw-large
python -B "$work/combined01/run_combined_large01.py" --godot $godot --joined-run test-results/mina_conjunta04 --output test-results/mina_conjunta04_grande --round 04
python -B "$work/combined03/run_southeast_capture03.py" --godot $godot --joined-run test-results/mina_conjunta03 --output test-results/mina_sudeste_janela
python -B "$work/combined04/run_northwest_capture04.py" --godot $godot --joined-run test-results/mina_conjunta04 --output test-results/mina_noroeste_janela
python -B "$work/combined04/archive_combined_mining04.py" test-results/mina_conjunta03 test-results/mina_conjunta04 test-results/mina_conjunta04_grande test-results/mina_sudeste_janela test-results/mina_noroeste_janela test-results/mina_conjunta04_laudo
~~~
