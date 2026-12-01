# Recolhimento oeste após o impacto

O piloto de impacto mantinha as duas palmas ligadas ao cabo, mas devolvia a picareta imediatamente à pose anterior aos 180 ms. No golpe de maior alcance, a palma dominante se deslocava 9,90 px de uma vez. A nova recolha conserva a origem da mão do K2 na primeira pose do K3 e volta para a pose base entre 180 e 260 ms. A rotação segue a mesma curva e é arredondada em passos de 2° para coincidir com os recortes das mãos. [Prévia animada](oeste_recolhimento_2x.gif) · [Quadro a 187 ms](oeste_recolhimento_2x.png)

| Troca K2 → K3 no extremo | Antes | Com recolha |
|---|---:|---:|
| Salto da palma dominante no instante exato | 9,90 px | 0 px |
| Salto no primeiro quadro a 30 Hz | 9,90 px | 1,41 px |
| Salto no primeiro quadro a 60 e 144 Hz | 9,90 px | 0 px |
| Giro na troca exata | 17° | 7° |

As cinco poses partem da origem já congelada no impacto. Todas chegam ao primeiro K3 com a palma dominante na mesma posição e giro de 7°. A camada de manga permanece na profundidade do corpo. As palmas continuam na frente do cabo. Cabeça, torso, quadris e pés usam os pixels da pose base. Cada recorte é de 32×24 e o atlas tem 455 pares de manga e palmas. A construção verificou 4.228 estados entre os limites de arredondamento, em 12 combinações do raster de origem. A paleta é derivada da pose original de recolhimento. [Atlas e pinos](west_recovery_atlas01.json) · [Recortes](west_recovery_atlas01.png)

As 60 sessões na cópia isolada repetiram os cinco golpes nas quatro picaretas a 30, 60 e 144 Hz. A bancada conferiu 2.880 poses e 480 quadros de recolhimento das transações reais. A verificação compara cada sessão com o laudo nativo do impacto. Os cinco pontos, a célula (18, 20), a janela de contato, as posições livres, as marcas W05 anteriores, o HP e a transação ficaram iguais. A candidata também conserva a nova marca no controle histórico anteriormente sem contato. As duas pegas foram verificadas no raster do próprio motor e conferidas com a projeção offline. [Recibo nativo](native_west_recovery01.json) · [Relatórios e fontes](native_west_recovery01.zip)

A prévia foi composta dos pixels assinados e inspecionada a 2×. O piloto preserva os arquivos e o recibo da fase de impacto.

## Controlador conjunto

Os dois atlas importados preservam os pixels dos pilotos. O controlador de ensaio verifica os pinos de origem e mantém a prioridade dos contatos W05. O novo alcance só entra quando a aproximação já foi admitida no cobre autoral 2×2 e o golpe anterior ainda tem um vão. O recolhimento reutiliza a pose congelada desse impacto.

Doze sessões passaram 17.838 verificações. A janela registrou o alcance máximo com os quatro níveis a 60 Hz e a posição central com inicial e lunar a 30 Hz. As outras três posições passaram por teclado com inicial e lunar, a 30, 60 ou 144 Hz. Foram conferidos 156 quadros com foco. A [prancha](joint01/native01/oeste_impacto_recolha_2x.png) mostra a preparação, o contato, a volta do cabo e o repouso. O [recibo e os originais](joint01/native01/receipt01.json) registram um efeito e uma transação por golpe. A área de ataque do inimigo cruza o herói durante a recolha em parte das capturas. A leitura conjunta da cena segue em BL-011.04.

A [regressão das rotas arquivadas](../../../bundle01/follow02/west_reach01/receipt01.json) conservou os 256 gestos, as 128 marcas e as 16 retomadas. O ensaio usa um seletor privado. A seleção do jogo normal ainda usa a família anterior.

## Reprodução

Use uma saída nova com o executável Godot console.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west_gap04/continuous01/recovery01'
python -B "$work/build_west_recovery01.py"
python -B "$work/preview_west_recovery01.py"
python -B "$work/run_west_recovery01.py" --godot $godot --output test-results/e1_w_recovery_review01 --tiers starter copper iron lunar
python -B "$work/archive_west_recovery01.py" test-results/e1_w_recovery_review01
~~~

