# Toque simultâneo fora do ensaio de campanha

A bancada de borda e toque 03 reproduziu um golpe oeste pago com somente o primeiro dedo sobre o joystick. A energia caiu de 100 a 95 e o relógio iniciou em 340 ms antes do toque em Usar. [Registro inicial](../../../test-results/e1_combat_feedback_edge_touch03/headless01/native/report01.json)

A captura seguinte confirmou a ordem no Godot. O MouseDown esquerdo emulado, com dispositivo −1, passou por `_input` e `_unhandled_input` antes de o ScreenTouch chegar a `_input`. Com a correção privada, o mouse emulado foi bloqueado, o joystick manteve 100 de energia, Usar iniciou um único golpe sul e o mouse comum continuou mirando. O ensaio passou com 3.330 verificações sem janela e 3.584 com janela, sem falhas, com nove capturas nativas. [Comparativo de eventos e resultados](../e1_touch_emulation_order_20261112/native_review01.json)

O ensaio de campanha com layout e rede03 começa pelo teclado e conserva o adaptador de toque de hash `fd781b80…`. A correção de toque tem ensaio próprio que carrega a cena normal com o adaptador candidato. [Ensaio da campanha](handoff_net03.md) · [Roteiro do toque na cena normal](../e1_touch_emulation_order_20261112/normal_net03_touch_handoff01.md)

