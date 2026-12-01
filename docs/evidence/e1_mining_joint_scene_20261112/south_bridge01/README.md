# BL-011.05 — pose intermediária sul

O controlador conjunto usa uma pose própria entre 164 e 190 ms. A cabeça inclinada e a paleta vêm do atlas assinado. Ombros e cotovelos foram redesenhados, com as duas palmas numa camada à frente do cabo. A ferramenta usa o recorte rígido do próprio material e gira em torno da pega, com as botas preservadas da preparação. A fonte não altera a seleção, a autoridade do impacto ou a duração. [Fonte e pegas](bridge_source01.json)

A prova da picareta inicial foi feita na pedra 2×2, faixa −4, com nove gestos reais e 1.890 verificações. A pose intermediária apareceu aos 166,7 ms a 30 Hz, aos 166,7 e 183,3 ms a 60 Hz, e em quatro quadros a 144 Hz. O início oficial de K1 permanece em 150 ms. A amostra de 30 Hz mostra a pose intermediária no único quadro entre 150 e 190 ms. O impacto permanece no limite de 190 ms e o gesto dura 475 ms.

Os seis acertos e os três gestos livres coincidiram com a matriz anterior em pé, célula, K2, dano, energia e marca. As duas pegas tiveram erros máximos de 0,690 e 0,704 px. Nenhum quadro intermediário forneceu testemunha de contato. [Laudo nativo](native_south_bridge01.json)

A captura a 60 Hz verificou 93 imagens com foco. Nos seis quadros da ponte, a leitura conservou os 104 pixels amostrados das botas e encontrou zero novos pixels da paleta de aço sobre o cobre. A prancha mostra as mãos descendo diante do peito antes da flexão do tronco e do impacto. A captura integral ficou em test-results/e1_south_bridge_gpu01/native_south_bridge_gpu01.zip. A amostra guarda nove PNGs originais assinados. [Prancha](capture01/bridge_preview01.png) · [Recibo](capture01/receipt01.json) · [Originais](capture01/original_samples01.zip)

Na mesma faixa −4, a picareta inicial na pedra 1×1 e a lunar na pedra 2×2 passaram mais nove gestos cada, a 30, 60 e 144 Hz. A comparação confirmou a mesma seleção, o mesmo K2 e as transações anteriores. A lunar manteve força 4 e a recompensa da quebra. Os três recortes somam 27 gestos, 63 quadros intermediários e 5.697 verificações. A prova em janela cobre a inicial na pedra 2×2. Cobre, ferro e outras faixas ficam para a ampliação. O candidato continua privado. [Inicial 1×1](native_south_bridge_starter_1x1_01.json) · [Lunar 2×2](native_south_bridge_lunar_2x2_01.json)

## Reprodução

Use a pasta original, as dependências assinadas do controlador conjunto e o Godot de console em $godot. Passe --gpu apenas quando a janela estiver livre.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/south_bridge01'
python -B "$work/draw_south_bridge01.py"
python -B "$work/run_south_bridge01.py" --godot $godot --output test-results/e1_south_bridge_replay01
python -B "$work/run_south_bridge01.py" --godot $godot --output test-results/e1_south_bridge_starter1x1_replay01 --size 1x1
python -B "$work/run_south_bridge01.py" --godot $godot --output test-results/e1_south_bridge_lunar2x2_replay01 --material lunar
python -B "$work/run_south_bridge01.py" --godot $godot --output test-results/e1_south_bridge_gpu_replay01 --gpu
~~~
