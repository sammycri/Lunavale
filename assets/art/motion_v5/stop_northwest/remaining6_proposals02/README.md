# Seis entradas NW restantes

Candidatas próprias de 29/10/2026 para BL-011.03, preservando NW3/NW7 já aceitas. Não aumentam cobertura aprovada nem alteram o catálogo normal.

| Entrada | Rota | Holds (ms) | Duração |
| --- | --- | --- | --- |
| NW0 | R0 → W0 → idle | 40 / 65 / 75 | 180 ms |
| NW1 | R1 → W1 → W0 → idle | 35 / 40 / 55 / 75 | 205 ms |
| NW2 | R2 → R3 → W0 → idle | 35 / 40 / 65 / 75 | 215 ms |
| NW4 | R4 → W4 → idle | 40 / 65 / 75 | 180 ms |
| NW5 | R5 → W5 → W4 → idle | 35 / 40 / 55 / 75 | 205 ms |
| NW6 | R6 → R7 → W4 → idle | 35 / 40 / 65 / 75 | 215 ms |

`prepare.py` executou e verificou quinze fontes/insumos exatos. Reutiliza exclusivamente o posicionador de pranchas do estudo NE, fixado por SHA no recibo; muda a resolução para a vista `up_left` própria. **Não espelha NE ou transfere anatomia, metadados ou aprovação dessa vista.** Cada recorte, pivô e registro vem do inventário NW e cada PNG atual foi conferido contra seu pin histórico.

O autor abriu as seis pranchas de chaves em 3×: plano da cabeça/roupa e alça/bolsa continuam coerentes. As rotas são hipóteses de recolha do apoio correspondente, sem atravessar a passada oposta para fabricar impulso. Precisam confirmar R2→R3 e R6→R7 sem nova propulsão, W1→W0/W5→W4 sem recuo e assentamento final sem troca instantânea de peso. Limites de alpha não provam apoio tridimensional. As pranchas CPU não são Main47 nem execução temporal.

Piloto posterior: `tests/review_run_stop.gd`, `--direction=up_left`, `--candidate=res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/sourceN/candidate.json`, diretório novo por caso e `--capture` somente no backend gráfico com foco disponível. Fonte, controlador e revisão óptica são critérios separados. A arena do harness não prova colisão/navegação e não publica o catálogo.

Zero pixels de jogo novos, gerações, custo, Godot, catálogo ou launcher alterados. As candidatas estão prontas para revisão independente; NW3/NW7 não aprovam seus prefixos automaticamente.
