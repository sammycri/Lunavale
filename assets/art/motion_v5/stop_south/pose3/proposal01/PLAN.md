# S3 — proposta CPU própria01

**Proposta viável para revisão da coordenação, ainda sem aceite de atuação.** Somente fontes existentes, roupa correta, zero pixel novo/job/custo. Nenhuma GPU, Godot, controlador ou publicação foi executada. Não herda o aceite de S7 e cobre apenas uma eventual soltura S/run3.

Recomendo **S3 publicada → raw2 com roupa corrigida → raw3 com roupa corrigida → idle original**, em 0,20 s. O objetivo aqui é encerrar o apoio oposto: na S3 o pé direito da tela já está baixo, enquanto na entrada S7 aceita era o esquerdo. A função dos intermediários e o ritmo foram reavaliados para esta entrada.

| Fonte | Início | Hold | Função proposta |
|---|---:|---:|---|
| S/run3 publicada | 0 ms | 40 ms | Preservar a fonte de soltura real |
| Raw2 derivada | 40 ms | 50 ms | Ponte curta de compressão/postura sobre o apoio direito existente |
| Raw3 derivada | 90 ms | 70 ms | Baixar o pé livre, com o apoio direito mantido |
| Idle original | 160 ms | 40 ms | Encerrar no neutro literal até 200 ms |

Fases `[0, .20, .45, .80]`. Não foi simplesmente copiado o tempo de S7: raw2 fica mais breve porque não precisa criar a mesma transferência de apoio. O assentamento de raw3 recebe mais tempo relativo. Não há tween, loop, deslocamento mundial ou truque de offset previsto.

## Leitura e alternativas

Examinei as oito poses run S publicadas, raw2/3 com a roupa corrigida, raw4 gerada e idle; examinei também as oito fontes walk S existentes com seus metadados reais. As pranchas estão em `boards/existing_sources_1x/3x.png`, `walk_sources_1x/3x.png` e `compare_routes_1x/3x.png`.

Na proposta selecionada, o apoio direito continua baixo entre S3, raw2 e raw3. O outro pé se recolhe aproximadamente um pixel em raw2 antes de descer em raw3 e chegar ao idle. Na leitura 1×/3× isso parece uma compressão breve de término, não um joelho e braço relançados para outra passada. **Essa é a dúvida a confirmar antes de aceitar S3:** se o recuo parecer um passo novo em movimento, a candidata deve ser retida. Não movi o ator nem o bitmap para esconder a mudança.

A ligação direta **S3→raw3→idle** foi considerada: conserva melhor a progressão da bota livre, mas o tronco passa à postura ereta e o alto da silhueta sobe cerca de 5 px nativos em uma única troca. Raw2 divide essa mudança em cerca de 2/3/1 px antes do neutro. Esses valores são extremos do alpha relativos ao pivô, **não medidas de articulação/cabeça ou nota de qualidade**. As imagens, além do número, mostram a mudança de inclinação e o alinhamento dos ombros de forma menos abrupta com a ponte.

**Walk5→idle** foi examinada como alternativa real, mantendo seu canvas 64×84, pivô `(32,70)` e registro originais. Não foi recortada para 64×64 nem recebeu pivô60 artificialmente. Sua postura já fica próxima do neutro e não melhora a ligação da cabeça/tronco que vem da S3. Raw4 também se aproxima do idle e não acrescenta uma ponte que justifique usar o endpoint redesenhado. Avançar para run4 ou rebobinar run2 traz gesto de corrida e foi descartado como fechamento.

A alça/bolsa permanece em todas as quatro fontes da proposta. A mudança dos olhos/franja em raw2/3 continua visível; o aceite de identidade de S7 não prova a entrada S3. Não a chamo de piscar intencional. Neste estágio não solicito nova pose: existe uma proposta de baixo custo para ser julgada primeiro. Se a coordenação não considerar a compressão legível, a decisão é retenção, sem geração ou pintura automática.

## Dados e limites

`candidate.json` conserva a estrutura literal da S3 publicada `(0,4)`, os intermediários já definidos `(0,0)` e idle original `(0,0)`, com pivô comum `(32,60)` e canvas 64. A entrada não é uma referência registrada reexportada. Não se reaplica o registro 4 aos raws, cuja referência já o incorporou. `source_inventory.json` foi resolvido em CPU na ordem v3/actions/v4/v5 do catálogo atual; isso não é uma nova chamada Godot a `Motion.visual`.

`boards/selected_keys_1x/3x.png` e `cpu_timeline30hz_1x/3x.png` mostram holds CPU em origem fixa com registro aplicado uma vez. As amostras após 200 ms usam o mesmo idle literal. Não são Main, câmera, rasterização 47/56 real, input, contato físico ou controlador. A linha é calibração visual; não uma colisão adicionada.

`selection_audit.json` guarda 26 fontes/snapshots, intervalos e a proposta, sem alegar PASS temporal. Todos os PNGs e metadados normais/históricos permanecem intactos. Nenhuma cobertura, AnimationReview ou ledger existente foi alterado. O próximo gate é a revisão desta sequência pela coordenação; um controlador só poderá ocorrer depois de autorização separada.
