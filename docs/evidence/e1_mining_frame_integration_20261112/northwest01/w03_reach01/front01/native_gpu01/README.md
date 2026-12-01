# Captura GPU do noroeste frontal

As duas sessões focadas no Godot registraram os casos de menor giro (−4°) e maior giro (−27°) com as picaretas inicial e lunar. Os quatro golpes foram acionados por teclado, na célula (30, 11), a 60 Hz. Foram preservados 18 PNGs originais de 960×540 com foco confirmado antes e depois de cada leitura. Os pixels dos PNGs conferem com os pixels lidos da viewport. [Laudo e hashes](report01.json)

A preparação fica acima e à esquerda do herói. Em ambos os alcances, a lâmina se aproxima da borda do cobre à esquerda durante o impacto e a segunda mão continua junto ao cabo. Na recolha, a lâmina se afasta e os pés permanecem na mesma posição do mundo. A revisão foi feita com o enquadramento original e recortes sem interpolação a 1× e 2×. [Inicial curta](originais/starter/curto_impacto.png) · [Inicial extrema](originais/starter/extremo_impacto.png)

A lunar quebra o cobre no primeiro golpe. Para revisar a silhueta junto à pedra, dois quadros diagnósticos mostram a mesma pose K2 com o minério vivo, antes da chamada. A bancada restaurou o relógio e executou o golpe real, com quebra, marca e recompensa. Os quadros com a pedra viva usam o sufixo `impacto_pedra_viva`. O aviso do golpe lunar curto ainda aparece à esquerda no caso extremo. A legenda de bancada no alto ocupa espaço junto ao texto de missão. Esses textos ficam fora da área do personagem e da pedra. [Lunar extrema com pedra](originais/lunar/extremo_impacto_pedra_viva.png) · [Quebra real](originais/lunar/extremo_impacto.png)

A captura foi feita no espelho privado da matriz frontal aprovada. O pacote conserva o código da bancada, os pinos, os registros de execução e os PNGs originais. A versão normal do jogo segue fora desta prova.

```powershell
$dir = 'docs/evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/front01/native_gpu01'
python -B "$dir/run_gpu_front01.py" --godot '<Godot console>' --label gpu02
```

