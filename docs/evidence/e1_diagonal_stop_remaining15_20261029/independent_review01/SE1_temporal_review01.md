# SE1 — revisão temporal independente

**Favorável somente à candidata executada** `assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source1/candidate.json`, SHA256 `9e135899e58658385c01d360a5fc871caf5fa1d21292b94d985762e7166e2c4d`. Rota: R1 → R3-reception → SE3-AI1 → SE3-AI4 → Idle; holds[35, 35, 45, 45, 75]ms.

A passada aberta deR1 fecha pela única recepçãoR3 e depoisAI1; R3 aparece nas capturas das três taxas. A recepção é rápida, porém a bota livre recolhe em direção ao apoio em vez de reiniciar extensão. Não leio salto de apoio ou corrida continuada. Braço, rosto e volume mantêm identidade sudeste; AI4→idle é estável. O risco prioritárioR1→R3 foi avaliado na sequência própria, sem herdar o terminalSE3.

Abri as paradas das três taxas30/60/144 em1× e nearest2× (últimoPNG de corrida, todos osPNG de parada capturados e doisidle seguintes) e a prancha completa60Hz em1×. Recortes absolutos[448,238,536,326] e[432,220,560,332], sem recentrar ator ou alterar originais. Método dePNG ordenado/relógio, sem alegar reprodução de vídeo. Os demaisPNG e emendas estão pinados, mas não alego tê-los aberto separadamente.

Pausa cobre parte do ator; o freeze funcional e a retomada visível são distintos. Movimento/dash interrompem sem pose antiga persistente no60Hz observado. Fim de dash pode sair parcialmente do crop; mapaAPI não prova navegação, e arena/calibração não aprovam colisão em cenários normais. As outras taxas têm aceite visual restrito à parada finita observada.

Recibosheadless/GPU fechadospassed=true, zero falhas, focoGPU verdadeiro e hashesbefore/after/current exatos. Esses contratos não substituem a avaliação de recepção acima. Pins e detalhes em`SE1_temporal_pins01.json` e`SE1_temporal_review01.json`.

Uma entrada de revisão apenas. Sem transferência por ponte, publicação normal, aceite das outras entradas ou encerramentoE1. AI2/3 integrais continuam retidas. Nenhum motor, janela, sprite ou candidata foi operado/alterado pelo revisor.
