# SW1 — revisão temporal independente

**Favorável somente à candidata executada** `assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source1/candidate.json`, SHA256 `e34031d689b939b0b83484470146334e2dd596d05600d6b117db12db73a71f5b`. Rota: R1 → R3-reception → SW3-AI1 → SW3-AI4 → Idle; holds[35, 35, 45, 45, 75]ms.

R1 passa por uma única recepçãoR3 visível nas três taxas, depoisAI1 eAI4. O braço recolhe e a perna livre fecha enquanto o apoio recebe o peso; a breve compressão não parece outro passo nem salto de apoio em1×/2×. Rosto e torso seguem sudoeste, e a bolsa conserva o lado. AI4→idle é estável. O risco prioritárioR1→R3 foi avaliado nesta ordem real, sem copiar o aceiteSW3.

Abri as paradas das três taxas30/60/144 em1× e nearest2× (últimoPNG de corrida, todos osPNG de parada capturados e doisidle seguintes) e a prancha completa60Hz em1×. Recortes absolutos[448,238,536,326] e[432,220,560,332], sem recentrar ator ou alterar originais. Método dePNG ordenado/relógio, sem alegar reprodução de vídeo. Os demaisPNG e emendas estão pinados, mas não alego tê-los aberto separadamente.

Pausa cobre parte do ator; o freeze funcional e a retomada visível são distintos. Movimento/dash interrompem sem pose antiga persistente no60Hz observado. Fim de dash pode sair parcialmente do crop; mapaAPI não prova navegação, e arena/calibração não aprovam colisão em cenários normais. As outras taxas têm aceite visual restrito à parada finita observada.

Recibosheadless/GPU fechadospassed=true, zero falhas, focoGPU verdadeiro e hashesbefore/after/current exatos. Esses contratos não substituem a avaliação de recepção acima. Pins e detalhes em`SW1_temporal_pins01.json` e`SW1_temporal_review01.json`.

Uma entrada de revisão apenas. Sem transferência por ponte, publicação normal, aceite das outras entradas ou encerramentoE1. AI2/3 integrais continuam retidas. Nenhum motor, janela, sprite ou candidata foi operado/alterado pelo revisor.
