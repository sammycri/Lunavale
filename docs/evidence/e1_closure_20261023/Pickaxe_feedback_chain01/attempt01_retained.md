# Tentativa analítica inicial preservada

`trace_attempt01.py` falhou antes de produzir trace/crops: o recorte analítico de128px ao redor do ator1× emx54 começava emx−10; o slicing NumPy do viewport ficou vazio e a comparação RGBA lançou `ValueError: operands could not be broadcast together with shapes (72,128,4) (72,0,4)`.

Correção em `trace01.py`: limitar somente os limites do recorte de evidência ao viewport, sem mover personagem, arte, ferramenta ou transform. Nenhum motor, PNG de origem ou código do jogo foi alterado. A tentativa inicial não é evidência de renderização.
