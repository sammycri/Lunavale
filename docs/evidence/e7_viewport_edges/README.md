# Travessia junto à borda real da janela

A câmera antiga reservava até 220 unidades de HUD nas laterais e somava a extensão das ferramentas mesmo durante caminhada. A transição usava o ponto certo no mapa, mas desenhava o personagem perto do centro da janela. No exterior da expansão, a cópia espelhada do piso preenchia a sobra e dobrava as trilhas. [Norte anterior](antes-norte.png) · [Oeste ultralargo anterior](antes-oeste-largo.png)

A câmera atual conserva a área segura do personagem junto ao limite do mapa. Ao norte, deixa espaço para a cabeça. O painel que cobre a silhueta reduz a opacidade durante a passagem. As placas ficam fora da faixa de caminhada, com largura ajustada ao nome. Fora da geometria jogável, os cantos dos tiles prolongam o material e as trilhas. [Oeste](expansao-960x540-west.png) · [Leste](expansao-960x540-east.png) · [Norte](expansao-960x540-north.png) · [Sul](expansao-960x540-south.png)

## Medições por viewport

Os pés foram medidos a cerca de quatro unidades do gatilho, no último trecho da caminhada. As rotas conservaram o ponto de contato, o destino e a chegada.

| Direção | Distância anterior até a borda da janela | Distância atual |
| --- | --- | --- |
| Oeste e leste | 280 a 348 px lógicos | 28 px lógicos |
| Norte | 265 px lógicos | 51 px lógicos |
| Sul | 180 px lógicos | 28 px lógicos |

Cada direção passou no jogo normal e na expansão. Os viewports lógicos foram 960 × 540, 960 × 720 em janela 4:3, 1320 × 540 e 1920 × 540. A bancada executou 32 travessias, 32 caminhadas até os cantos e 16 deslocamentos em interiores ou minas. Salas e galerias compactas se mantiveram centradas nos eixos menores que a janela. O fundo da Aurora teve a mesma cor dos dois lados do antigo limite no quadro ultralargo. [Medições anteriores](antes.json) · [Medições atuais](movimento.json) · [Jogo normal 4:3](normal-1024x768-south.png) · [Oeste ultralargo](expansao-1920x540-west.png) · [Canto](expansao-960x540-canto-0.png) · [Casa](expansao-1024x768-farm_house.png) · [Aurora](expansao-1920x540-mine.png)

Os testes de encaixe, amortecimento, estabilidade e enquadramento de pesca passaram 14.281 verificações, incluindo recortes simulados e origem inteira. O ensaio de apresentação passou 309 verificações. As capturas vieram da RTX 3060 Ti com OpenGL Compatibility no Windows, por entrada de teclado em uma janela isolada. [Roteiro da janela](../../../tests/test_e7_viewport_edges.gd) · [Câmera e recortes](../../../tests/test_pixel_camera.gd) · [Apresentação do mundo](../../../tests/test_e7_world_presentation.gd)
