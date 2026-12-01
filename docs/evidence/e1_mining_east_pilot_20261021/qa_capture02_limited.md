# QA final limitado — pilotoE/captura02

21/10/2026. **Parecer favorável ao pilotoE nas sequências30/60Hz examinadas; ressalva temporal100/400ms encerrada.** A correção de fronteira aparece nos novos quadros sem introduzir defeito visual de pega, face, cabeçote, apoio, recuperação ou repetição nos dois contextos de profundidade e no vazio. É aceite limitado de piloto capturado com picareta inicial, não publicação da família, certificação das oito vistas/tiers, percepção humana em tempo real ou conclusão de BL-011.05/E1.

Não executei motor, não alterei fontes/arte e **não assistiMP4**. A evidência visual lida é a sequência de PNGs/timestamps: reaproveitei a leitura completa dos399 quadros30/60 da captura01 onde os bytes permanecem iguais e revi as nove pranchas02 em1×, focando todos os24 quadros alterados e seus vizinhos. Vídeos existem como artefatos para reprodução separada; sua existência não foi tratada como se tivessem sido assistidos.

| Artefato de captura02 examinado | SHA256 |
| --- | --- |
| [capture_review02/timeline.json](capture_review02/timeline.json) | `14386b8c11aba059afebd2600d453f184bfe831294449a3f2c70c53fcac00923` |
| [capture_review02/manifest.json](capture_review02/manifest.json) | `caa296dfff9c5def189f5239f2439ea7f5cf68bf35e79ab7b43aaaecde8daee6` |
| [capture_review02/capture01_comparison.json](capture_review02/capture01_comparison.json) | `8de012ebbb03da19ba18fc56020664f1961601f691ba3c75d748e20b8c265c0f` |

## Comparação independente

Recalculei os hashes dos **1032 PNGs originais de viewport de cada captura**, comparei os pares por caso/índice e confrontei ambos os manifests. Resultado:1032 pares, **24 diferentes**, zero divergências entre arquivo/hash/índice registrados; todos os633 quadros de144Hz são byteidênticos. Isso confirma por verificação própria a lista de diferenças fornecida pela coordenação, sem confiar apenas no resumo do JSON.

| Taxa/casos | Índices alterados por caso | Quantidade |
| --- | --- | --- |
|30Hz: vazio, minério nosplit, minério offset−4/split|f9,f18,f27,f36|12|
|60Hz: vazio, minério nosplit, minério offset−4/split|f18,f36,f53,f71|12|
|144Hz: três casos|nenhum|0|

Todos os registros ativos de captura02 também satisfazem o esperado independente por índice inteiro/taxa (`key_index==expected_key_from_independent_time`), sem divergências nesta conferência. Li `capture02.log`: PASS4907 checks/9casos/1032frames/18tokens/0falhas, sem avisos/erros no arquivo. O timeline registra hashes estáveis e teardown liberado. Essas contagens corroboram a integridade/fluxo; não substituem o julgamento visual.

## Quadros alterados e conclusão visual

Os antigos quadros deK0 na fronteira100ms agora mostramK1; os antigos deK3 na fronteira400ms mostramK4. Isso ocorre no primeiro e no segundo ciclo, tanto em vazio quanto em minério/split/nosplit. Os vizinhos preservam a sequência0→1→2→3→4 e as emendas para idle; não surgiu frame intermediário estranho, deslocamento do ator ou troca de fonte corporal.

Na nova duração de avanço/recuperação, as duas mãos altas permanecem distintas e conectadas ao shaft, sem ferramenta invadindo rosto/cabelo. O contato e o assentamento conservam as duas pegas, a inclinação do tronco e a elevação da perna distante; o apoio próximo permanece estável. O cabeçote continua acima das solas no fim e a mão distante está inativa na recuperação. Split/nosplit não introduzem corte novo de mão/cabo nem cabeçote solto. O segundo gesto repete essas relações e o equipamento desaparece somente quando a ação volta ao idle.

Contato140ms, fim475ms e quadros de idle/restante da ação são visualmente byteidênticos aos da captura01 nas taxas examinadas. O contato continua observado no primeiro passo após140ms (166,667ms a30Hz;150ms a60Hz), sem antecipação de efeito por selecionar avanço. O retorno ao idle continua no primeiro passo de término (500ms/483,333ms). Isso é amostragem por atualização, diferente do atraso adicional corrigido em100/400, que coincidem com o passo e agora mudam de chave nessa própria amostra. O teste [boundaries01](qa_clock_fix_read_review.md) sustenta os checkpoints literais exatos, incluindo140/475, com janela de normalização≤1ns.

A leitura do pilotoE30/60 e a correção temporal ficam aceitas neste escopo. Não encontrei defeito concreto remanescente nesses quadros que impeça a consolidação do piloto. Para144Hz, este QA confirma identidade dos633 pares de arquivos, **sem reivindicar leitura visual própria** dessas12 pranchas; a revisão paralela dessa taxa deve acompanhar a consolidação da coordenação. Qualidade percebida em reprodução/interação humana, dispositivos/plataformas e expansão da família continuam fora deste parecer.

## Cadeia de evidência preservada

O [gate dos corpos](qa_raw02_visual.md), o [gate estático](qa_static02_composite.md) e a partição sem perda/recoloração continuam válidos porque as fontes e perfil artísticos não mudaram. [Capture01](qa_capture01_30_60.md) guarda o achado original; [QA do fix](qa_clock_fix_read_review.md) registra a correção/prova lógica; este documento encerra sua ressalva pela confirmação dos novos pixels. Não reclassificar raw01 reprovado ou provas sintéticas como animação válida.
