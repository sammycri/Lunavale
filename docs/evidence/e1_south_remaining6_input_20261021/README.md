# Seis paradas S — controle isolado e revisão independente, 21/10/2026

Parecer favorável **restrito, por candidata**, para a coordenação decidir o aceite. Nenhuma parada foi publicada no catálogo normal ou adicionada ao AnimationReview por esta rodada. A cobertura corrente permanece 10/64 até os aceites finais.

| Origem S/run | Seleção literal | Headless | GPU | Quadros | Leitura visual independente |
|---|---|---:|---:|---:|---|
| 0 | R0→R7→T2→T3→idle, 0,24 s | 349 | 701 | 352 | Recolhe o gesto aberto e planta; não retorna a um novo impulso de corrida. |
| 1 | R1→R2→T2→T3→idle, 0,24 s | 349 | 562 | 213 | O avanço curto até R2 fecha o apoio existente; braços descem e o corpo se assenta. |
| 2 | R2→T2→T3→idle, 0,20 s | 331 | 556 | 225 | Plantada curta, seguida de recolhimento da perna livre; não vejo nova passada. |
| 4 | **Direta** R4→T2→T3→idle, 0,20 s | 331 | 598 | 267 | Evita a aterrissagem extra da alternativa via R7. A troca rápida de braço/cabeça continua visível, mas lê como encerramento nesta amostra. |
| 5 | R5→R6→R7→T2→T3→idle, 0,28 s | 367 | 666 | 299 | Continuação curta da passada já aberta, uma transferência final e assentamento; sem repetição de arranque. |
| 6 | R6→R7→T2→T3→idle, 0,24 s | 349 | 666 | 317 | A ponte recolhe o braço e encerra o apoio; não relança o joelho para outro ciclo. |

R = roupa publicada da corrida S; T2/T3 = as duas fontes de parada já existentes com roupa corrigida, sem alterar corpo. A proposta original de S4 via R7 permanece retida e intacta. Cada entrada Rn conserva canvas, pivô e registro (0,4); T2/T3 têm registro zero incorporado em sua própria referência; idle é a fonte original normal. Não houve novos pixels, jobs, geração, offset por bbox ou edição do controlador.

## Evidência e revisão

Para cada `sourceN/`: `headless01/headless_result.json`, `gpu01/result.json`, `audit.json`, filmes `gpu01/review.mp4` e `detail_3x.mp4`, PNGs originais em `gpu01/frames`/`seams`, pranchas em `boards/`. `60_finite_1x.png` mostra o tamanho efetivamente renderizado; `30/60/144_settle_only_3x.png` são ampliações nearest dos pixels capturados. Examinei essas sequências consecutivas nas três frequências e a continuidade de entrada/término em 1×. Os filmes preservam todos os PNGs em 30 fps explícitos, com contagem conferida por ffprobe; o parecer não decorre apenas de contagens.

A roupa mantém alça/bolsa durante as seis sequências. As diferenças de franja/olhos entre corrida, T2/T3 e idle permanecem visíveis, particularmente em 3×; não foram chamadas de piscar nem corrigidas por alinhamento. Na escala real não vejo troca dominante de identidade que bloqueie estas seis hipóteses restritas. O corpo se eleva ao assentar após as poses baixas da corrida. O movimento da câmera continua visível no cenário e foi separado da posição mundial, que permanece fixa durante toda atualização de parada.

Todas as poses finitas, inclusive o último frame com a fonte idle original, aparecem nas três frequências de cada candidata. Isso não significa que toda última pose de corrida imediatamente anterior à soltura esteja no filme de 30 fps: os PNGs pontuais `outgoing`/`entry` provam a entrada exata mesmo quando a amostragem do filme passa por outra pose de corrida.

## Controle, fontes e limites

O genérico **inalterado** `tests/review_run_stop.gd` abre Nova história/prológo por input, cria uma calibração declarada por frequência em (2048,25; 2048,25) e chega à origem Rn por teclado depois de observar outra pose. Depois da calibração não atribui posição para encaixar parada. São três frequências de atualização 30/60/144, captura de 30 fps e cinco casos por origem: fim finito, pausa, movimento, dash e transferência de mapa por API.

82 fontes têm baseline real anterior aos seis headless, cópias byte a byte e conferência após as seis GPU. Incluem scripts normais, catálogos, projeto, seis candidatas, PNGs e o executor desta rodada. Nenhum arquivo normal foi modificado; `project.godot` local foi preservado. `audit_media.py` é um observador CPU criado depois desse baseline e não é apresentado como fonte carregada pelas capturas. O snapshot completo está em `source_snapshot/payload`, com `.gdignore` no pai.

90 emendas ocupadas (15 por candidata), zero diferenças entre saída e entrada; ocupação mínima 683 pixels da paleta do ator, evitando comparação de recortes vazios. Os casos congelam posição/estado/fase na pausa e cancelam para walk/dash/idle nos respectivos comandos. A pausa tem menu que oculta o ator: o congelamento é evidência de estado, não demonstração de anatomia por trás do menu. A transferência de mapa é uma chamada de API, não prova de navegação até um limite. Os saves são isolados por processo/frequência e removidos pelo harness; o save pessoal não é usado.

As seis execuções passaram sem perda de foco, falhas ou avisos do motor; não houve retakes nesta rodada. A maior discrepância acumulada da amostragem de 30 fps é aproximadamente 4,167 ms em 144 Hz, abaixo de um update de 6,944 ms. Os filmes CFR não inventam uma cadência de física diferente.

Esta prova não certifica outras direções, combate, ferramenta, navegação de mapa, exportação ou as demais 48 combinações de direção/soltura. A decisão de contar aceites e publicar permanece da coordenação. Resultados agregados e hashes de filmes em `audit_summary.json`; índice completo em `index.json`.
