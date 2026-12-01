# NE3/NE7 — decisão da coordenação

21/10/2026. **Aceitas as duas entradas somente para a sessão AnimationReview.** A coordenação examinou os recortes Main nativos e ampliados3× em30/60/144 atualizações e recebeu parecer independente favorável de QA. NE3 termina a aterrissagem em W0, comprime e sobe ao repouso sem outra passada; NE7 recolhe em W4 e fecha a perna livre sem relançamento. Roupa/alça e orientação NE mantêm a identidade. A elevação final da cabeça permanece visível, mas lê como saída da compressão nesse escopo.

O [dossiê real](e1_northeast_stop3_7_input_20261021/) preserva319/323 verificações headless e564/649 gráficas,571 PNGs capturados e136 fontes antes/snapshot/depois estáveis. Cada candidato tem15 emendas de entrada ocupadas sem diferenças; as três poses aparecem em todas as taxas. Na amostragem30fps de NE7/144Hz, W4 aparece uma vez; isso limita a mídia, sem esconder o corte ou afirmar amostragem de cada update. Posição mundial fica fixa durante a parada; pausa e cancelamentos para movimento/dash/mapa passaram. O mapa é API de ciclo de vida, não navegação.

GPU01 de NE3 está retida:87 falhas exclusivamente de foco, fontes estáveis; NE7 dessa tentativa não iniciou. Após diagnóstico, GPU02 repetiu os mesmos candidatos/harness/guardas em diretório novo e passou. Não houve bypass de foco, mudança de pixels/registro/timing ou importação. As pranchas/filmes novos usam somente os PNGs efetivamente capturados.

Os candidatos são literais: NE3 R3→W0→idle,40/65/75ms; NE7 R7→W4→idle,45/65/75ms. A aceitação não se transfere às outras seis entradas NE, NO/SE/SO, oito oeste ou NPCs. Cobertura passa de24 para26/64, com38 pendentes; nenhum conjunto parcial foi publicado no catálogo normal.

A integração posterior da [sessão26](e1_animation_session/current26_20261021/README.md) tem prova própria headless/Windows:233 fontes,37 JSONs, quatro eventos de entrada por execução, save isolado e restauração/liberação corretas. Não atribui launcher26 à regressão54, que usava18, nem encerra BL-011/E1. Picareta/minérios em revisão continuam fora dessa sessão.
