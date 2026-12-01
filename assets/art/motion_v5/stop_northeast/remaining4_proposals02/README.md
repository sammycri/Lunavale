# Quatro entradas NE restantes

Candidatas próprias de 29/10/2026 para BL-011.03, preservando as entradas NE2/3/6/7 já aceitas. Não acrescentam cobertura aprovada nem alteram o catálogo normal.

| Entrada | Rota | Holds (ms) | Duração |
| --- | --- | --- | --- |
| NE0 | R0 → W0 → idle | 40 / 65 / 75 | 180 ms |
| NE1 | R1 → W1 → W0 → idle | 35 / 40 / 55 / 75 | 205 ms |
| NE4 | R4 → W4 → idle | 40 / 65 / 75 | 180 ms |
| NE5 | R5 → W5 → W4 → idle | 35 / 40 / 55 / 75 | 205 ms |

`prepare.py` executou e verificou dez fontes literais. Os JSONs preservam cada recorte, pivô, registro e PNG; não há geração, alteração de pixels de jogo, translação por silhueta ou motor executado pelo autor. As pranchas `keys`, `neighbors` e `CPU30` apenas colocam os quadros em seus registros nativos. O hold depois do fim nas pranchas serve à observação e não acrescenta duração à candidata. A vista/dataset é própria; nenhum aceite N, NE2/3/6/7 ou NW é herdado.

Inspeção do autor em 3×: roupa, alça, bolsa e direção mantêm identidade. Os riscos temporais estão explicitados em cada `selection.open_visual_gate`: W0/W4→idle muda sobreposição das botas e plano da cabeça; W1→W0 e W5→W4 devem recolher a perna, sem parecer passo reverso; R5→W5 comprime o corpo mais rapidamente. A duração não corrige um desenho rejeitado. Revisão independente e controlador real continuam obrigatórios.

Depois de liberar a fonte, usar o harness existente `tests/review_run_stop.gd`, com `--direction=up_right`, `--candidate=res://assets/art/motion_v5/stop_northeast/remaining4_proposals02/sourceN/candidate.json` e um `--evidence-root=res://test-results/NOVO` por execução. `--capture` exige janela gráfica e foco. O harness testa a própria entrada em 30/60/144 Hz, pausa e interrupções; sua arena declarada não prova navegação/colisão contra obstáculos nem a família completa. Coordenação executa o motor, autor não.

Fonte congelada para a coordenação executar os quatro pilotos. Valores de aceitação, publicação e cobertura continuam falsos até revisão posterior.
