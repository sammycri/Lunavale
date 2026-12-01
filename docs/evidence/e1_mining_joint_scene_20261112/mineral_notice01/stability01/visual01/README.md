# Captura do aviso estável na borda

A captura usa o controlador privado assinado no [laudo headless](../native_notice_stable02.json). A bancada reproduz o cobre 2×2 na faixa sul −4 px e aplica as mesmas margens assimétricas. Em cada resolução, guarda o gesto livre, a primeira seleção e o golpe junto à colisão. São nove quadros originais por gesto, com amostras antes da emissão, no primeiro quadro do aviso, no par 60/61 que continha o salto e depois da expiração.

O arquivador confere os hashes, o foco e a resolução real de cada PNG. A região da caixa deve conter glifos no primeiro quadro do aviso. No 640×360, exige também o fundo do cartão da HUD. Depois da expiração, a contagem cai nas mesmas regiões. A prancha usa recortes dos PNGs nativos. A captura é privada.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/mineral_notice01/stability01/visual01'
python -B "$work/run_notice_stable_visual01.py" --prepare-only
python -B "$work/run_notice_stable_visual01.py" --godot $godot --output test-results/e1_notice_stable_visual01
~~~

`--viewport regular` e `--viewport compact` permitem executar as reservas de janela separadamente. `--archive-only` usa os arquivos já capturados e recebe `--archive` com uma pasta nova de saída.

## Resultado

Os dois viewports foram capturados no tamanho lógico real. Os 54 PNGs passaram na verificação de origem e hash. Nos quatro impactos, o aviso apareceu no primeiro quadro após a quebra e expirou na amostra 83. Na borda regular, os quadros 60 e 61 mantiveram a faixa inferior. Em 640×360, o texto e o fundo do cartão permaneceram na mesma caixa durante toda a amostragem. [Prancha](capture01/aviso_estavel_borda01.png) · [Recibo](capture01/receipt01.json) · [Originais](capture01/native_notice_stable_visual01.zip)
