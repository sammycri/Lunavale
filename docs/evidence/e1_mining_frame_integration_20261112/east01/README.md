# Três faixas do leste no controlador base

O leitor escolhe a faixa a partir dos pés capturados na célula de 32 px. A paleta do nível, o quadro de impacto e o ajuste de pegada ficam fixos no começo do gesto. O ajuste atua na ferramenta e nas palmas ao longo da descida e do retorno. A seleção do minério continua na célula, com a mesma consulta de linha de visão do controlador base.

A comparação com o compositor assinado passou em 67.600 poses dos dois ramos, com 11 deslocamentos e 80 quadros que usam a manga específica da primeira pose. O teste inclui posições fracionárias, os limites de faixa, os limites da projeção e os relógios da descida. [Recibo e originais](native01/receipt01.json)

Na mina, o personagem chegou às três faixas por teclado. Foram 48 gestos a 60 Hz nos quatro níveis, com cobre 1×1 e 2×2. A célula congelada, a marca, a energia e a recompensa passaram nas 24 sessões. Depois, as duas ordens das cinco direções passaram em 80 gestos e oito retomadas por Continuar. Em janela, o golpe livre e o acerto da lunar nas três faixas produziram 186 quadros. [Prancha](native01/leste_tres_faixas_2x.png) · [Arquivo das provas](native01/native_east01.zip)

A família continua no seletor de ensaio. O oeste, o nordeste e o noroeste exigem suas próprias variantes de posição e de profundidade.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/east01'
$env:LUNAVALE_MINING_EAST_BAND = 'high'
python -B "$work/run_frame_east01.py" --godot $godot --output test-results/e1_frame_east_high_new --direction right
python -B "$work/run_east_reader01.py" --godot $godot --output res://test-results/e1_frame_east_reader_new
~~~

Para repetir as outras faixas, use `center` e `low`. O caso padrão usa a reserva 2×2 e a ordem alternada usa a 1×1. Sem `--direction`, a sessão percorre as cinco vistas. Com `--gpu`, o roteiro captura os quadros da sessão em janela.
