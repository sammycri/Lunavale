# Tentativa intermediária — não é o aceite final

As fontes listadas no manifest não mudaram durante este lote.30Hz completou877quadros e60Hz868quadros, incluindo as quatro pressões de parede e a margem; não houve falha amostrada de câmera inteira, corpo caminhável ou banda central. Os PNGs lógicos originais estão preservados aqui.

144Hz entrou no menu de pausa no quadro83 e o percurso foi interrompido. O filme `interrupted_144.mp4` conserva essa sequência. O primeiro harness não observava notificações de foco, portanto **perda de foco externo é hipótese, não causa confirmada**. Não é evidência de travessia completa a144Hz.

A pesca chegou à mordida e a um novo toque que capturou o peixe. A checagem de energia ao final foi um erro do harness: `Game.tick` regenera energia após0,7s; a repetição mede os3pontos imediatamente no lançamento.

O cálculo de faixas de1920×1080 neste manifest também está incorreto: foi derivado do `CanvasLayer.get_screen_transform`, que retornou1×. A própria transformação final do viewport registrada no mesmo arquivo é2× com origem0,0; a apresentação é2× sem faixas. Em1440×810, a transformação final é1× com origem240,135. O probe independente de área segura investigará a implicação disso para os controles antes da captura final.

`render_visual_space.gd.txt` é o harness exato desta tentativa. As matrizes e métricas permanecem válidas dentro desses limites;151checagens com2falhas não constituem um PASS final.
