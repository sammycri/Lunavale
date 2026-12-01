# BL-077 · Margem e passarela do Remanso

O piloto trata a curva da trilha até o primeiro trecho de tábuas. A terra seca transita para barro mais escuro e musgo junto à água. A soleira de madeira liga as tábuas da aproximação ao píer, com veios nas pranchas e uma viga visível acima dos apoios. A arte acompanha a linha da margem da cena. A superfície caminhável continua no retângulo de madeira usado pelo jogo. [Código da margem e do píer](../../../scripts/e3_marsh.gd)

## Antes e depois

O vídeo mostra a mesma caminhada antes à esquerda e depois à direita, a 960 × 540 em cada lado. Em ordem, há ida e volta em tempo seco, seguida de ida e volta na chuva. Os quadros saíram da cena de distribuição em uma tela Xvfb privada. [Comparativo em movimento](remanso-antes-depois.mp4)

- Junção da trilha e do píer no mesmo ponto. [Antes](01-antes.png) · [Depois](02-depois.png)
- A boia afunda em água livre durante a chuva, com linha e instrução de recolhimento legíveis. [Fisgada na chuva](03-fisgada-chuva.png)

## Reteste da distribuição

A bancada iniciou uma Nova história com save descartável. No Brejo, percorreu o acesso ao píer nos dias 1 e 4, com calendário seco e chuvoso. Confirmou que fora das tábuas a margem bloqueia a água, recusou o arremesso distante e lançou do píer, com a boia sobre água e fora do convés. Ao recolher na fisgada, registrou uma recompensa de dois peixes por sessão. Em seguida, voltou a pé até a terra firme. O percurso passou em Godot 4.7.2 sem janela e no Xvfb privado. [Roteiro de teste](../../../tests/test_e7_remanso.gd)

No Windows, a prova sem janela usa `LUNAVALE_REMANSO_PROFILE` apontando para o mesmo diretório descartável de `APPDATA` e `--script res://tests/test_e7_remanso.gd`. A captura opcional usa `LUNAVALE_REMANSO_CAPTURE` numa sessão com renderização.
