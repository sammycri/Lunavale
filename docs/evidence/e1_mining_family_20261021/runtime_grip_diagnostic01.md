# Falha real de pega fracionária · flow_real01

A matriz com perfil real `profile_pending01.json` (SHA2634faf9244fccc9af9d117fd8035b75e8acf25021fbed854e31fcf9a6374696) terminou com216 casos/24848 registros e144 falhas. O modo era headless, sem PNGs de gameplay: isso comprova a falha da preparação geométrica do runtime, não substitui QA visual. As32 composições estáticas anteriores não tinham exposto esse contexto fracionário.

Todas as144 amostras inválidas pertencem a oito casos: `down_right`/`down_left`, quatro tiers,60Hz,vazio. SóK0 falha, nos dois ciclos:0/16.667/33.333/50/66.667/83.333/100/116.667/133.333ms,18 registros por caso. K1..4 e os demais casos não produziram essa falha.

| Vista | Pés reais capturados | Origem corporal raster | Origem ferramenta raster | Erro primário aproximado | Erro secundário aproximado |
|---|---|---|---|---|---|
| SE |753.789916992188,625.789916992188|727,575|761,591|0.85009|2.04262|
| SW |879.150024414063,625.789916992188|852,575|873,591|0.81789|2.06061|

A reprodução Python com operaçõesfloat32 indica que o socket secundário acaba emy582.59375 e o grip da ferramenta emy584.63025. O problema é a combinação de distância nativaP→S e quantização47/56, não tier, célula, alvo, clock ou direção escolhida. Os números Python são aproximações diagnósticas; o próximo report do próprio Godot é autoridade.

O harness recebeu instrumentação somente fora da produção: `pose_error` do resolve direto e `pose_diagnostic` com chave lógica, contexto/origem capturados, retângulos/body/toolorigins reais arredondados, sockets/grips mundiais, erros1/2, active/visible e motivo do SemanticRenderer. Não altera desenho, fonte, tolerância2px, origem, câmera, alvo ou fallback. Além disso, a lista `seen` deixou de presumirK0: agora ele só conta se a amostra inicial realmente foi válida. O gate já estava reprovado pelos144 erros, mas a ausência real de uma chave também deve ser registrada.

Freeze de diagnóstico do harness: `d7411a5076dfe5b5b73baca1fba9ff8b59940effdccab6e524632806ed3d6842`. Main85fd5ae5…/helperf3c5759b…/perfilpending01 permanecem intactos por esta frente. Nenhum Godot foi executado por este agente.

## Candidato autoral de design, ainda sem aceite de runtime

O designer confirmou porRGBA pontos internos de pele verdadeira e propôs somente metadata fixaK0:

- SE: manterP/origin(40,18), usarS(41,10), rotação`atan(1/8)`.
- SW: manterP/origin(25,18), usarS(24,10), rotação`-atan(1/8)`.

Distância nativa√65≈8.0623 versus8 da ferramenta. Não há mudança de imagem, deslocamento por posição mundial ou mascaramento da falha por visibilidade. A coordenação/design ainda montam a revisão completa, incluindo os outros problemas artísticos identificados pela QA.

A sondagem numérica do candidato nos seis pés/contextos reais de cada vista dá máximosP/S: SE0.8501/0.9313, SW1.1097/1.0874. Nos pés originalmente inválidos: SE0.8501/0.9313, SW0.8179/0.9039. Uma sondagem finita adicional com100 pares independentes de fraçõesx/y também ficou abaixo de1.18px; isso não é prova universal nem valida pixels/palmas. A56px, a diferença secundária aproximada é0.06226px. Esses resultados foram enviados a design/coordenação para avaliação, sem escrever clips/PNG/perfil.

O próximo gate precisa preservar o run01 e verificar o novo perfil real, os mesmos pés naturais, as composições estáticas e a matriz completa. Não se aprova a família, sua publicação ouBL-011.05 com este diagnóstico.
