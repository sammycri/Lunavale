# Oito vistas de mineração no controlador base

As oito direções e os quatro níveis passaram juntos em 128 gestos a 60 Hz, nos dois percursos gerados. Foram 64 acertos, 48 quebras e 12.492 verificações, com oito cancelamentos pelo menu seguidos de Continuar. O teste usou entrada real, cobre 1×1 e 2×2, compra de melhorias e progresso isolado. A arte, a célula e a faísca foram avaliadas no mesmo Main de ensaio, com o World instalado. O seletor do jogo continua na família anterior.

O [leitor nordeste](../northeast01/README.md) preserva a preparação livre e o deslocamento do corpo superior. Ao encostar no cobre 2×2 da célula (17, 3), só a cabeça passou à frente da reserva enquanto ela permaneceu viva. Depois da quebra, a cabeça voltou à profundidade original e o deslocamento do golpe permaneceu. O impacto ficou em (558,5; 110,5) nos quatro níveis. O ensaio inicial preservou 1 HP e os três níveis melhorados quebraram o depósito.

Uma atualização de 90 ms atravessou toda a pose visível de impacto. O evento de mineração avaliou o metal e a superfície na chave de contato antes de alterar o HP. Os seis acertos atrasados em nordeste e noroeste reproduziram o ponto de impacto, o custo e o resultado do relógio normal.

As três capturas com avisos e barras juntos conferiram 620 PNGs focados. A lunar repetiu as oito vistas e oito quebras da sessão sem janela. Os ensaios nordeste inicial e lunar mostraram, respectivamente, contato com a pedra viva e quebra. Os nove avisos foram registrados no quadro de cada quebra, sem interseção com as barras. A prancha tem recortes ao redor do personagem e do alvo. Os originais representativos preservam as mensagens inteiras. O número de dano recebido pelo jogador, visível perto da cabeça no recorte leste, pertence a outra trilha de feedback e segue em BL-011.04.

[Oito vistas com a lunar](native01/oito_vistas_lunar_2x.png) · [Nordeste antes, durante e depois do contato](native01/nordeste_2x.png) · [Recibo](native01/receipt01.json) · [Relatórios e amostras originais](native01/native_combined01.zip)

O aceite continua condicionado à varredura de aproximação entre as posições ensaiadas e aos demais materiais e tamanhos de minério. A arte de cobre usada aqui continua em revisão.

## Reprodução

Importe os PNGs candidatos uma vez, com a pasta principal aberta no Godot. Na raiz, com o console do Godot em `$godot`, use saídas novas. Os nomes abaixo também são usados pelo arquivador.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112'
$native = "$work/northeast01/run_frame_northeast01.py"
$visual = "$work/combined01/run_frame_combined01.py"
python -B $native --godot $godot --output test-results/e1_frame_all_base01
python -B $visual --godot $godot --output test-results/e1_frame_combined_visual01 --materials lunar --routes standard --gpu
$env:LUNAVALE_NORTHEAST_REPLAY = '1'
python -B $native --godot $godot --output test-results/e1_frame_ne_archive03 --routes alternate --direction up_right
python -B $visual --godot $godot --output test-results/e1_frame_combined_ne_visual01 --materials starter lunar --routes alternate --direction up_right --gpu
$env:LUNAVALE_MINING_SLOW_CONTACT = '1'
python -B $native --godot $godot --output test-results/e1_frame_ne_slow01 --materials starter lunar --routes alternate --direction up_right
$env:LUNAVALE_NORTHWEST_REPLAY = '1'
python -B $native --godot $godot --output test-results/e1_frame_nw_slow01 --materials starter lunar --direction up_left
Remove-Item Env:LUNAVALE_NORTHEAST_REPLAY, Env:LUNAVALE_NORTHWEST_REPLAY, Env:LUNAVALE_MINING_SLOW_CONTACT
python -B "$work/combined01/archive_frame_combined01.py" test-results test-results/e1_frame_combined_archive_new
~~~
