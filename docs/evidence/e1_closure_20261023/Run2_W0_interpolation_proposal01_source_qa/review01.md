# QA independente de fonte — Run2/left

**Favorável somente à execução isolada do controlador da candidata Run2/left**, seis poses em 235 ms. O gate não aprova a animação em movimento, não transfere aceite do piloto Run3 e não adiciona cobertura à sessão normal.

## Fonte e prefixo

Auditoria própria: **88 verificações, zero falhas**, sem executar motor/desktop. Candidate `d5ba9efa…`, wrapper `5efc291f…`, seis PNGs, quatro catálogos e referências do handoff permanecem nos hashes pinados. A composição dos catálogos foi lida na ordem real v3→actions→v4→v5. Metadados completos de Run2, Run3, W0 e idle correspondem às fontes normais. O clip começa exclusivamente em Run2, não em Run3; a presença de Run3 como pose interna não concede seleção nessa outra entrada.

Li R2/R3/W0/AI1/AI4/idle em 1×, na prancha nativa registrada e na projeção analítica 47/56, além dos vizinhos históricos. R2 mantém torso inclinado e braço recuado; R3 reduz a extensão dos braços, recolhe a perna livre e compacta a silhueta antes do W0. A passagem preserva o mesmo personagem e tem uma recepção intermediária visível, em vez de saltar diretamente da corrida para a pose vertical. Não identifiquei um buraco estático dominante de anatomia/apoio que obrigue a reter o prefixo antes do teste. Isso não demonstra desaceleração física ou fluidez temporal.

As extremidades de alfa registradas foram medidas novamente: R2 x29…30/y58, R3 x30…34/y58, W0 x27…31/y59; AI1/AI4/idle terminam em y59. São observações de pixels, não medições de carga, joelho ou sola anatômica. Canvas64², pivô32,60 e registros R2/R3(0,2), W0(0,1), AI1/AI4/idle(0,0) permanecem literais. Nenhum crop/posição foi ajustado pela bbox. O material de QA foi montado em coordenadas declaradas; a projeção CPU é analítica e não prova o raster GPU fracionário.

O trecho W0→AI1→AI4→idle foi lido novamente dentro desta sequência. A abertura do rosto/peito e a exposição da manga/cuff progridem até o idle, sem reutilizar AI2/AI3 retidos. AI1 muda o ângulo da cabeça e AI4 aproxima a roupa do endpoint; a diferença teal→olive e o volume de ombro/cuff precisam continuar sob observação temporal. Não usei o parecer temporal Run3 para aprovar esse trecho nesta entrada Run2. O gate integral AI retido e a hipótese estática anterior permanecem intactos.

## Timing e harness

Hipótese própria de permanências: 30/40/35/40/30/60 ms; inícios 0/30/70/105/145/175 ms. A soma é 235 ms e as fases correspondem aos valores declarados. As grades ideais de origem zero visitam as seis poses em 30/60/144 Hz. A primeira pose dura só 30 ms: a coleta futura precisa confirmar a costura de entrada e os samples reais, sem alegar que uma gravação ilustrativa de 30 Hz cobriu toda fronteira. O gate não autoriza prolongar holds ou inserir blend para esconder um salto.

O wrapper reutiliza o probe congelado. Exige candidata/direção/pins explícitos, gate independente ligado a `source_frame:2` e aos hashes da candidata e wrapper, além do gate estático da seleção AI. Recusa CLI/gate inválido antes da construção de Main e do slot de teste. O corpo do probe verifica saída/entrada path/rect/pivô/registro, fontes negativas, direção, posição fixa durante parada, pausa/movimento/dash/mapa por API e teardown. Só instala a candidata em memória e recarrega o catálogo; o output deve ser novo. Estas são verificações de fonte do caminho, não resultados de execução dos negativos ou lifecycle nesta candidata.

Limites herdados: captura ilustrativa30Hz, sem hash pré-encoder, foco registrado como falha e não sticky-abort, mundo sem obstáculos, pausa coberta pelo menu, transferência de mapa por API. Uma coleta com loader errors, foco inválido ou teardown falho deve ser retida mesmo que o processo retorne0. A coordenação deve verificar as importações dos PNGs AI antes do positivo. Nenhum teste de plataforma, publicação ou playback humano está concedido.

## Comandos para a coordenação

Usar o SHA real do `review01.json` deste diretório em `<QA_SHA>`. Primeiro parse e recusa sem gate; depois headless com output novo. Só com console/resultado limpos executar GPU em outro output novo.

```text
<godot> --headless --path . --check-only --script res://tests/review_west_interpolation_run2.gd
<godot> --headless --path . --script res://tests/review_west_interpolation_run2.gd
<godot> --headless --path . --script res://tests/review_west_interpolation_run2.gd -- --direction=left --candidate=res://assets/art/motion_v5/stop_west/Run2_W0_interpolation_proposal01/candidate.json --candidate-sha=d5ba9efad695c0a4c977c80d4044ce4a10a7af379d10b82792bfbb929e72b8ea --execution-gate=res://docs/evidence/e1_closure_20261023/Run2_W0_interpolation_proposal01_source_qa/review01.json --execution-gate-sha=<QA_SHA> --evidence-root=res://test-results/west_Run2_AI_controller_headless01
<godot> --path . --script res://tests/review_west_interpolation_run2.gd -- --direction=left --candidate=res://assets/art/motion_v5/stop_west/Run2_W0_interpolation_proposal01/candidate.json --candidate-sha=d5ba9efad695c0a4c977c80d4044ce4a10a7af379d10b82792bfbb929e72b8ea --execution-gate=res://docs/evidence/e1_closure_20261023/Run2_W0_interpolation_proposal01_source_qa/review01.json --execution-gate-sha=<QA_SHA> --evidence-root=res://test-results/west_Run2_AI_controller_GPU01 --capture
```

Não alterei candidata, wrapper, fonte PNG, catálogos, sessão31, produção ou gates anteriores. O próximo gate é temporal, próprio de Run2, e pode reter qualquer uma das transições da sequência completa.
