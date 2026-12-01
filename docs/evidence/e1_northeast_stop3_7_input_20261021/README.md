# NE3/NE7 — controlador, GPU02 e revisão independente

21/10/2026. As duas candidatas foram capturadas pela coordenação e auditadas aqui somente em CPU. **Parecer independente favorável no recorte destas duas entradas**, detalhado em `independent_review.md`; a coordenação decide o aceite/integração. Não se publicou parada normal, alterou launcher/backlog ou extrapolou às outras seis entradas NE. E1 permanece aberta.

| Entrada | Headless | GPU02 | PNGs sequenciais | Updates | Eventos de input | Emendas ocupadas exatas |
|---|---:|---:|---:|---:|---:|---|
| NE/run3 |319 |564 |245 |623 |132 |15 pares,622 pixels do ator,0 diferenças |
| NE/run7 |323 |649 |326 |832 |132 |15 pares,653 pixels do ator,0 diferenças |

Ambas as GPU02 terminaram com zero falhas/erros/avisos e **136 fontes antes/snapshot/depois idênticas**. São84 PNGs pontuais de emendas além dos571 sequenciais. A auditoria verifica foco ativo em todos os frames aceitos; não reexecuta Godot, importação ou GPU. O placar prova contrato/captura, não a qualidade da atuação por si.

## Fontes, input e isolamento

Candidatas próprias em `assets/art/motion_v5/stop_northeast/pose3_7_proposals01/source{3,7}/candidate.json`, literalmente preservadas: NE3 R3→W0→idle,40/65/75ms (.180s); NE7 R7→W4→idle,45/65/75ms (.185s). Canvas64×64/pivô32,60; run/idle registro0,0; W0/W4 registro0,3. A fonte de run mora na pasta histórica `hero/dash/up_right`, mas é a imagem efetivamente atribuída ao estado run após overlays, não um aceite de dash emprestado.

`tests/review_run_stop.gd` foi usado inalterado, SHA`e1e1921fb8b4f6ceb01f3d3627135aaffb8551f9a0db3c6f5eada5e9532f09db`. A captura atravessa título/prólogo por input, Shift+direção NE, observa outra fase da corrida antes da fase3/7 e então solta as teclas. Há uma única calibração explícita em2048.25,2048.25 por frequência; depois os deslocamentos são input. Os pés fracionários realmente obtidos no fim da rota permanecem fixos no assentamento, conferidos pelo harness em Vector2 exato. O fundo quadriculado é calibração, não cenário aceito.

Foram feitos os casos finite, pausa com Escape/Continuar, novo movimento, Ctrl/dash e transferência por `set_region` API, em30/60/144 updates/s. Pausa congela estado/fase/posição; movimento interrompe para walk, dash para dash e map limpa a parada para idle. A imagem de API map não certifica navegação/UI ou apresentação completa de uma troca de mapa. O modal de pausa pode cobrir o ator; o congelamento vem também do estado real registrado. Saves temporários por PID/frequência e teardown preservam o progresso pessoal, sem exportação.

## Tentativa inválida preservada

NE3/GPU01 completou564 verificações/245 quadros, mas teve **87 falhas de foco** e foi retida. Não houve outra falha registrada e NE7/GPU01 não foi executada. `gpu02_decision.json` documenta a decisão manual de coordenação de uma nova janela exclusiva. O novo wrapper difere do anterior **somente** no diretório gpu01→gpu02, verificado novamente em `terminal_readback_gpu02.json`. Nenhuma guarda, tolerância, arte ou harness foi alterado para obter aprovação. Não se usa GPU01 como prova temporal aceita nem se a sobrescreve.

## Mídia derivada dos PNGs reais

`audit_media_gpu02.py` deriva do auditor N6 anterior, com diff/proveniência em `media_derivation_gpu02.patch/json`. Mudanças: duas fontes3/7, NE/up_right, caminhos novos gpu02/boards_gpu02, guardas explícitas de conclusão/foco/direção e conferência final das136 fontes. As verificações de emendas ocupadas≥300 e igualdade exata, posição, pausa, cancelamentos e cadência foram mantidas.

Por fonte:

- `boards_gpu02/{30,60,144}_finite_1x.png`/3×: sequência anterior/assentamento/idle, crops dos PNGs originais, com estado/fase.
- `{30,60,144}_settle_only_3x.png`: todos os frames de assentamento realmente capturados; nearest, sem interpolar, redesenhar ou alinhar por silhueta.
- `{30,60,144}_entry_pairs_1x.png`: saídas/entradas ocupadas, preservando o registro.
- `gpu02/review.mp4`: tela960×540; `detail_3x.mp4`: crop288×336 rotulado,30fps. FFprobe confirma245/326 frames e durações8.166667/10.866667s, sem descartar PNGs. H264 é mídia de leitura; igualdade é medida nos PNGs originais.
- `audit_gpu02.json`: hashes de todos os PNGs/mídias, retângulos de crop, contagens, estados e relógios. O crop acompanha a câmera da captura; não reposiciona o ator no mundo.

As três poses aparecem nas três frequências. NE7/W4 tem **uma amostra no filme144Hz**, frame238, não duas; a duração executada continua a da candidata. O erro acumulado de captura em relação a30Hz é, no máximo, .004166667s nas taxas144, menor que um update144 (.006944444s). Os relógios30/60 são exatos a erro numérico de1e−14s. Não se inventam frames para preencher a amostragem.

`terminal_readback_gpu02.json` acrescenta seis comparações ocupado-candidato-idle→idle normal:775 pixels de paleta/0 diferenças em cada par, mantendo mundo fixo. Isso sustenta a emenda final para a mesma fonte idle, sem declarar que o corte anterior W0/W4→idle seria automaticamente bom.

## Fechamento

O método de leitura independente foi a sequência ordenada dos PNGs realmente capturados, estados/tempos e pranchas1×/3×; as mídias foram codificadas/auditadas sem uma nova tomada ou alegação de reprodução por UI. `index.json` fecha este dossiê no estado de conclusão. `source_snapshot/payload` mantém os bytes anteriores e `.gdignore` está no pai, acima do projeto copiado. Não se inventa baseline global anterior à coleta documentada. Decisões posteriores de coordenação/sessão não pertencem retroativamente às136 fontes.
