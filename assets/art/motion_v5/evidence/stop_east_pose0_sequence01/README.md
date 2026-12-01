# Parada E/0 — sequência local01, revisão temporal

Filme de autoria `review.mp4`,960×540,180quadros/30fps/6s, pelo Main real47px e Motion sampler de produção. Fixture `settle_pose0` somente em memória; posição fixa fracionária(250,25;350,25). Não usa input/controlador, não move o ator e não publica catálogo normal. Main/ResourceGeometry/MiningStroke permaneceram congelados e com hashes iguais antes/depois. Os25fontes exatos estão em `source_snapshot/`, listados em `snapshot_report.json`; `.gdignore` evita importar as cópias.

**Parecer de autoria favorável à passagem temporal para revisão independente.** O pré-apoio recolhe a perna sem reabrir corrida; revisão02 assenta a sola; post mantém esse apoio e baixa as mãos, inclusive a distante, por trás do tronco. O assentamento compartilhado E/2/fonte7 parece compatível em1× nesta entrada e chega ao idle sem relançar passada. Esse compartilhamento **ainda precisa do parecer independente específico de E/0**; o aceite anterior de E/2 não o aprova automaticamente. Não iniciei o piloto de controlador.

## Ordem e rastros

`stop_east/pose0/sequence_01/candidate.json` contém seis poses:

1. E/0 original completo: PNG/recorte/pivô/registro(0,1), sem substituição.
2. `pre.png`: derivação local Workbench de E/0,223pixels em membros,0cores novas; um breve pré-apoio sem arrastar a sola já plantada.
3. Revisão02 já aceita como insumo: sola/cuff corretos, dicionário de canvas/pivô/registro herdado intacto.
4. `post.png`: derivação local da revisão02,190pixels em membros,0cores novas; sola próxima y55..58 mantida exata. Mão distante recolhe atrás do corpo; cabelo central e rosto frontal permanecem exatos.
5. E/2/fonte7, **proposta explícita de pose assentada comum**, com seu dicionário original aceito, incluindo crop(0,8,64,64), pivô e registro(0,0). Não é empréstimo de todo o clip E/2 e não recebe um offset para encaixar.
6. Idle E original completo e registro(0,0).

Pre/post têm receitas, máscaras, guardas, recibos e IDs em `stop_east/pose0/sequence_01/`. Nenhum bitmap foi escalado, rotacionado ou reposicionado por quadro. Diferenças de registro entre as derivações e as fontes exatas estão declaradas; não são compensação automática de alinhamento.

## Onde conferir

`strip_1x.png` mostra as seis poses pelo Main; `consecutive_26_33_1x.png` e `2x.png` recortam os mesmos pixels do primeiro evento. No filme há três passagens completas:

| Quadros | Verificação |
|---|---|
|26→27;80→81;134→135|Corrida realmente na pose0→entrada exata: zero pixels diferentes no recorte do ator.|
|28..31;82..85;136..139|Pré-apoio, apoio02, post e assentamento compartilhado; todas as poses aparecem em30fps.|
|32→33;86→87;140→141|Saída no idle original→idle normal: zero pixels diferentes.|

O zoom3× é nearest do mesmo recorte1×, não outra renderização. `result.json` mantém timeline/estados/fases de180quadros. `review_metadata.json` guarda hash do filme e o estado restrito dos gates. Não há inferência sobre física/colisão, pausa/cancelamentos,30/60/144, novo contrato de mineração ou outras solturas. Essas provas pertencem ao próximo piloto de controlador, após a leitura temporal independente.

Custo desta sequência:0 incluídas/US$0; orçamento separado de parada permanece2/5 consumidas,0reservadas. Fontes anteriores, quadro isolado e revisão02 permanecem preservados.
