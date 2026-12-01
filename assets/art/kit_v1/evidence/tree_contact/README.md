# Contato da árvore no controlador real

Ver `result.json` para fonte, metadados, percursos e frames. Fonte 192×192, pivô(88,182), base nativa 21×10 no tronco inferior. Escala global 47/56, Main/controller/câmera/oclusão reais, mundo substituído apenas na fixture. A rota faz aproximação frontal, pressão sul, contorno oeste, passagem atrás da copa, pressão norte, contorno seco leste, retorno e dash.

Resultado: 243 verificações PASS;214 quadros em 7,13 s a30fps com 60 atualizações, zero perda de foco, nenhuma atribuição de posição depois do spawn e zero acesso ao save pessoal. O vídeo é uma apresentação da simulação controlada, não benchmark ou entrada humana. Hashes de runtime/catalog/fontes permaneceram iguais durante a tomada. Cena/áudio liberados.

`trunk_south.png`, `behind_canopy.png`, `trunk_north.png` e `dash_recovery.png` são capturas lógicas1×. `walk.mp4` tem960×540/30fps. A aceitação de aparência e a geometria final do kit continuam com revisão independente; estes resultados não encerram E1 sozinhos.
