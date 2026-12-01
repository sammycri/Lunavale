# Roupa S — família candidata01

Estado: **autoria e preservação concluídas; conjunto de roupa estático aceito pela coordenação**. A coordenação aceitou a revisão02 de S7 como insumo estático e autorizou a extensão gratuita somente a S/run0..6 e à roupa dos raw2/3 da parada retake02. O aceite veio da coordenação após leitura das pranchas; o autor desta extensão não aprovou independentemente a própria arte. A atuação dos raw2/3 permanece sem aceite.

São sete novos PNGs de corrida e dois derivados de parada, editados no PixelLab Workbench, mais uma cópia literal da S7/revisão02 já aceita. Nenhuma geração AI, geração incluída ou cobrança em USD. Os nove recibos e as inspeções estão em `workbench_receipts.json`.

Cada corpo foi examinado e recebeu receita própria: S0..3 deslocam o peito/cintura para a direita; S4..6 recolhem a alça sob o pescoço e posicionam a bolsa na cintura correspondente. Os raw2/3 têm suas próprias alturas de gola/cintura. As áreas permitidas e os pixels antigos/novos estão em `mask_contracts.json` e `recipes/`; não houve colagem do torso nem transformação de bitmap.

A alça mantém as bordas escuras e usa a face clara de couro da paleta do idle. A bolsa continua pequena, sombreada e dentro da silhueta já opaca da roupa. Na leitura do autor, a presença do acessório fica coerente nas oito poses, sem apagar a oclusão de braços. Esta observação é estática; não certifica estabilidade em movimento.

## Preservação

`audit.json` compara 36.864 pixels e confirma 495 alterações autorizadas nos nove resultados. Todo alpha, RGBA exterior à máscara, rosto/cabelo/pescoço protegido, mãos e parte inferior das pernas/apoio são literais. Os PNGs normais e as cópias de origem continuam iguais aos SHA de `sources.json`. S7 é byte a byte a revisão02 aceita (SHA d9bb623e…). Os registros permanecem (0,4) para os oito run e (0,0) para raw2/3: estes já nasceram da referência com registro incorporado. Não se aplica outro deslocamento.

`candidate_run_down.json` é o clip candidato para override em memória. Reproduzi em CPU a ordem de merge de ActorMotionCatalog (v3, actions, v4, v5), comparei os caminhos/registros com o Motion.visual real da auditoria histórica e alterei **somente os oito frame.path**. `resolved_run_down_original.json` e `candidate_clip_context.json` guardam a comparação e os hashes. Isso não é uma nova execução da Godot nem prova de importação. O clip normal não foi publicado.

`candidate_stop_frames.json` fornece apenas os dois derivados de roupa. Não escolhe duração, sequência ou controlador de parada. A retake02 histórica continua retida no escopo original.

## Pranchas e limites

- `boards/run_native1x.png` e `run_native3x.png`: original/candidato S0..7, fontes de 64 px, registro aplicado uma vez na calibração comum, sem alinhamento por bbox.
- `boards/stop_native1x.png` e `stop_native3x.png`: raw2 original/derivado, raw3 original/derivado e idle S.
- `boards/run_cpu47_diagnostic.png`: diagnóstico CPU com escala aproximada 47/56 e arredondamento declarado; **não é Main, Canvas ou gameplay**.
- `diagnostics/masks_3x.png`: máscara magenta sobre a fonte, não um asset candidato.

A coordenação concluiu a captura focal separada de corrida S, walk S e idle em `docs/evidence/e1_south_clothing_input_20261021` e comunicou aceite visual restrito à roupa. O handoff técnico do autor está em `main_capture_author_note.md`: 182 checks reportados, 117 PNGs, todas as oito poses de corrida visíveis e 40 fontes/snapshots conferidos. Isso não é um segundo aceite artístico independente da própria autoria. Nenhum novo Godot/GPU foi executado por este autor. A parada exige seu próprio gate temporal; a atuação dos raw2/3 continua pendente. A publicação normal será uma decisão subsequente da coordenação. A auditoria histórica de 79 fontes permanece intacta e não foi reescrita como baseline desta autoria.

Decisões e orçamento estão em `ledger.json`; falhas de preparação preservadas em `preparation_history.md`.

Após este handoff, o arquivo de snapshots foi organizado em `source_snapshot/payload/`, protegido por `.gdignore` no pai, para evitar a descoberta do projeto arquivado pelo importador. Os 20 payloads e hashes históricos foram preservados; veja `relocation_20261021/README.md` e `verification.json`. Os candidatos e o clip não mudaram.
