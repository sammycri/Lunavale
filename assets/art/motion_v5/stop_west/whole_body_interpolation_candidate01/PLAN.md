# Uma candidata isolada — entrada real Run3/left

23/10/2026. **Metadados e preflight, sem engine/arte/controlador executado.** Terminal W0 é uma pose de caminhada, não o índice obrigatório da corrida. Esta candidata pertence somente a **Run3/left**; não cobre Run0/1/2/4/5/6/7, as oito entradas ou a sessão AnimationReview30.

## Prefixo: separar a recepção da ponte AI

O primeiro pedido de investigar Run0 encontrou um bloqueio: o histórico `diagnostic01/source0_proposal01/candidate.json` usa R0→W7→W4→idle, não W0, e seu próprio prefixo foi retido. R0 apoia a extremidade opaca da bota posterior emx39/40,y58 registrado. W0 termina emx27…31,y59. Na passagem direta, braços/contrabalanço e apoio fechariam de uma vez. Esse diagnóstico permanece em `Run0_prefix_retained01.json`; não há candidata/runner Run0 nem duração para esconder esse salto.

A coordenação autorizou investigar as entradas que realmente chegavam a W0. R1 exigia W1 e R2 exigia R3 antes de W0, aumentando o prefixo. Escolho **R3→W0**, o prefixo mais simples do histórico: R3 já baixa os braços e recolhe a perna livre; W0 recebe essa aproximação de apoio sem atravessar a fase R4 que reabre o impulso. A extremidade opaca inferior R3 éx30…34,y58 registrado, contra W0x27…31,y59. Esses números são observações de alfa, **não medição de carga ou junta**. Joelho/plantada e ausência de telescopagem continuam sujeitos ao gate independente do prefixo, apesar de sua plausibilidade estática anterior.

Comparações existentes lidas, sem montar/pintar novos PNGs: `diagnostic01/source1_keys_3x.png`, `source2_keys_3x.png`, `source3_keys_3x.png`, `source0_neighbors_3x.png` e `source0_selection_comparison_3x.png`; terminal selecionada nas pranchas de `W0_interpolation_AI01_author_review/hypothesis02`. O gate independente `c87317f0…` libera apenas planejar o timing do terminal0→AI1→AI4→idle. Ele não aprova Run3, execução, normalização GPU ou cobertura.

## Fontes e registro

O frame de entrada é o **Run3 normal literal**, atualmente `hero/dash/left/03.png`, SHA `8aed3378…55ca0`, rect64²/pivô32,60/registro(0,2). O nome de pasta dash é histórico; o catálogo o usa como run. O contrato ActorTransitions exige que path/rect/pivô/registro da entrada sejam iguais à fonte de saída, portanto nenhum PNG AI substitui essa primeira pose.

W0 no clip continua `hero/walk/left/00.png` literal, registro(0,1). Seu PNG normal não muda. A derivada nativa registrada e raw00 do job AI foram provadas iguais aos4096RGBA de W0 deslocado uma linha para baixo; funcionam aqui como prova de origem da ponte. **Não são licença para mudar o registro original ou fazer fitting.** A equivalência de canvas nativo não demonstra igualdade rasterizada em todo transform fracionário47/56; a captura futura deve confrontar a costura real sem trocar a fonte para fazê-la passar.

AI1/AI4 usam os PNGs brutos pinados, canvas64², pivô32,60, registro(0,0). Idle final é o PNG e os metadados normais literais. Seus `hand` não foram medidos: Run3/W0/idle conservam os defaults históricos `hand_authored=false`; AI1/AI4 carregam os defaults não autorados do idle. Eles não certificam ossos/palmas e nenhum overlay de ferramenta faz parte desta parada. Não há offsets de alvo, crossfade, tint, novo corpo ou PNG.

## Proposta temporal autoral

| Início | Pose | Permanência candidata |
| --- | --- | --- |
|0ms|Run3 literal|40ms|
|40ms|W0 literal reg1|35ms|
|75ms|AI1 reg0|40ms|
|115ms|AI4 reg0|30ms|
|145ms|Idle literal|60ms|
|205ms|Fim da transição; idle normal|—|

**205ms é uma hipótese de trabalho, não timing observado de Stardew.** Precedentes próprios consultados: oesteR3 antigo180ms(40/65/75), NW3 185ms(40/70/75), NE2 215ms(35/40/65/75). Preservo o Run3 inicial40ms e distribuo a recepção entre W0/AI1/AI4, reduzindo as antigas esperas de W0/idle em vez de acrescentar holds longos à sequência velha. AI1 tem40ms e AI4, já próxima ao endpoint,30ms; o idle literal chega em145ms. Não há obrigação de terminar o ciclo quando novo movimento/dash interromper. A aprovação estática não demonstra que essas durações funcionam: se cabeça/ombro/roupa ou apoio derem um estalo, reter a candidata em vez de alongar hold/crossfade para mascarar.

## Harness isolado, ainda sem autorização de execução

`tests/review_west_interpolation_run3.gd` é um wrapper novo do probe congelado `tests/review_run_stop.gd`. Reutiliza input real, captura da fonte exata,30/60/144, posição fixa durante parada e cancelamentos por pausa/movimento/dash/mapa; não copia o controlador. Só instala o clip em memória sob preview e recarrega os catálogos ao terminar. Os probes antigos, Main, ActorTransitions, catálogos/pointers e sessão30 permanecem intactos.

O wrapper exige **gate independente de fonte+harness**, ainda a ser emitido, e hashes explícitos antes de construir Main. O gate deve declarar `approved_for_isolated_controller_playtest:true`, `direction:"left"`, `source_frame:3`, `candidate_path`, `candidate_sha256`, `harness_path` e `harness_sha256` exatos. O gate de hipótese estática não substitui esse aceite. Com gate faltante/trocado, CLI deve recusar antes de Main/save. Outros índices/vistas continuam sem candidato; o contrato herdado prova seleção negativa. O output deve ser diretório novo em `res://test-results/`.

CLI para a coordenação **somente após** QA/parse e gate real:

```text
--path . --script res://tests/review_west_interpolation_run3.gd -- --direction=left --candidate=res://assets/art/motion_v5/stop_west/whole_body_interpolation_candidate01/candidate.json --candidate-sha=<SHA candidato> --execution-gate=<res://gateQAreal.json> --execution-gate-sha=<SHA gate> --evidence-root=res://test-results/west_Run3_AI_hypothesis02_controller01 --capture
```

Limites herdados do probe devem permanecer explícitos: coleta30Hz ilustrativa junto de atualizações30/60/144, sem prova de captura exata de cada fronteira; focus check que registra falha e invalida o resultado, não a lógica sticky-abort do novo capturador de mineração; teardown/save isolado do probe, sem teste de descoberta humana. Nenhum desses checks aceita arte por contagem. Root e QA revisarão a candidata/harness antes de qualquer execução; podem reter pelo prefixo ou costuras AI.
