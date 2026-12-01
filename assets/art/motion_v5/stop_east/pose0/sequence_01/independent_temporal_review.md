# E/0 sequência01 — parecer temporal independente

21/10/2026. **Favorável à sequência de autoria e ao compartilhamento específico da pose E/2 fonte7 nesta entrada E/0. Pode seguir ao piloto de controlador.** Não é publicação da parada parcial nem aceite automático de outras fases da corrida.

Conferi `evidence/stop_east_pose0_sequence01/strip_1x.png`, os oito quadros consecutivos26..33 em1×/2× e as três passagens temporais dos PNGs, com sua duração de0,18s. O pré-apoio recolhe a perna que estava suspensa; o apoio02 planta a sola sem reabrir a passada; post baixa o antebraço e recolhe a mão distante para trás do tronco. A posição compartilhada E2/7 apruma o corpo e continua o repouso antes do idle.

A passagem post→E2/7 é a mudança mais marcada de tronco/cabeça, mas o apoio já está estabelecido, a roupa e a identidade se mantêm e o movimento lê como acomodação curta, sem nova impulsão ou perna relançada. Em1× não identifiquei bloqueador de volume/apoio que exija outra geração antes de testar a soltura real. Essa avaliação é específica ao encadeamento atual; o aceite anterior do clip E/2 não foi usado como substituto.

Todas as seis poses aparecem em30fps: entrada27, pre28, apoio29, post30, E2/7 em31 e idle32, repetidas em81..86 e135..140. Conferência independente dos PNGs dos pares26→27,80→81,134→135 e32→33,86→87,140→141: zero pixels diferentes no recorte que contém o ator, com ocupação576/613pixels, sem comparar espaço vazio. A saída mantém o idle original, não um neutro parecido. O dicionário completo da fonte7 reutilizada é exatamente o correspondente no candidato E/2, incluindo seu recorte e registro0,0; não foi aplicado offset de compensação. As derivações E/0 mantêm0,1 como declarado.

As25fontes conferem byte a byte com os snapshots e com o disco atual. Filme180quadros/30fps, primeiro PTS0 e último5,966667s, SHA256 `1eca62a190ab586654ed09efa587446a0bd4695db8d2822c7476a2751a4d719a`. Auditoria e a tentativa auxiliar inicial de recorte vazio, explicitamente inválida e corrigida, estão em `docs/evidence/e1_mining_stroke_render_review_20261021/`. Não houve nova execução de GPU, escala/retoque de arte ou alteração de fontes nesta revisão.

O ator desta bancada está fixo em posição fracionária e as fases são fornecidas pelo harness. Ainda faltam deslocamento real e soltura na fase0,30/60/144Hz, interrupções/colisão/pausa e leitura das emendas com câmera em movimento no controlador. Não inferi essas provas do filme estático, nem aceite de mineração, outra vista, outra fase ou catálogo normal.
