# SE2 — revisão temporal independente

**Favorável somente à candidata executada** `assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source2/candidate.json`, SHA256 `10e231e2a082592475c11654e103acf3b3294b00db7376632705537eda9cc35a`. Rota: R2 → R3-reception → SE3-AI1 → SE3-AI4 → Idle; holds[35, 35, 45, 45, 75]ms.

R2 estendido passa pela recepçãoR3, visível nas três taxas, e a base fecha emAI1 antes de assentar emAI4. A perna livre recolhe e o peso desacelera, sem segundo impulso ou ciclo adicional. O torso e a face continuam sudeste; a bolsa não muda de lado eAI4→idle não acrescenta passo. A recepção própriaR2→R3 é favorável na ordem capturada.

Abri as paradas das três taxas30/60/144 em1× e nearest2× (últimoPNG de corrida, todos osPNG de parada capturados e doisidle seguintes) e a prancha completa60Hz em1×. Recortes absolutos[448,238,536,326] e[432,220,560,332], sem recentrar ator ou alterar originais. Método dePNG ordenado/relógio, sem alegar reprodução de vídeo. Os demaisPNG e emendas estão pinados, mas não alego tê-los aberto separadamente.

Pausa cobre parte do ator; o freeze funcional e a retomada visível são distintos. Movimento/dash interrompem sem pose antiga persistente no60Hz observado. Fim de dash pode sair parcialmente do crop; mapaAPI não prova navegação, e arena/calibração não aprovam colisão em cenários normais. As outras taxas têm aceite visual restrito à parada finita observada.

Recibosheadless/GPU fechadospassed=true, zero falhas, focoGPU verdadeiro e hashesbefore/after/current exatos. Esses contratos não substituem a avaliação de recepção acima. Pins e detalhes em`SE2_temporal_pins01.json` e`SE2_temporal_review01.json`.

Uma entrada de revisão apenas. Sem transferência por ponte, publicação normal, aceite das outras entradas ou encerramentoE1. AI2/3 integrais continuam retidas. Nenhum motor, janela, sprite ou candidata foi operado/alterado pelo revisor.
