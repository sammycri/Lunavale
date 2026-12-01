# N3/N7 — controle isolado e revisão independente

21/10/2026. Parecer independente favorável **restrito** às hipóteses N3→N4→walk N4→idle e N7→N0→walk N4→idle, 0,22 s. A coordenação ainda decide o aceite; esta rodada não aumenta a cobertura corrente 16/64 nem publica paradas no catálogo normal.

| Origem N/run | Headless | GPU | Quadros | Emendas ocupadas |
|---|---:|---:|---:|---|
| 3 | 339 | 594 | 255 | 15, cada uma com 816 pixels da paleta do ator e zero diferenças |
| 7 | 339 | 671 | 332 | 15, cada uma com 822 pixels e zero diferenças |

As duas sequências mostram todas as quatro poses nas frequências 30/60/144. `retake02/source{3,7}/boards/60_finite_1x.png` mostra o tamanho efetivamente renderizado; `30/60/144_settle_only_3x.png` amplia os pixels nearest. Os filmes `gpu01/review.mp4` e `detail_3x.mp4` incluem todos os PNGs, em 30 fps explícitos e com contagem conferida por ffprobe. `audit.json` por candidata e `retake02/audit_summary.json` guardam resultados, poses, posições, cadência e hashes dos filmes.

O parecer visual está em `independent_review.md`. A leitura favorece uma plantada finita, recolhimento dos braços e assentamento, sem nova passada. A compressão curta da cabeça/ombros ao entrar em W4 é visível e não foi escondida com offset. Roupa, alça e identidade da cabeça vista por trás permanecem contínuas na escala real; não há rosto/olhos frontais nesta vista. Nenhuma qualidade de corpo futuro, NPC ou ferramenta é inferida daqui.

## Tentativa inicial e adaptação de metadados

O primeiro headless N3 foi recusado **antes de Main e dos checks**: a proposta CPU declara source_frame no topo, mas o genérico exige clip.transition_from.frames. O guard estava correto. `source3/headless01/engine.log` e `INVALID.md`, wrapper e baseline77 permanecem preservados. Não houve N7 ou GPU nessa tentativa, nem repetição automática.

A coordenação autorizou adapters novos em `assets/art/motion_v5/stop_north/controller_adapters01/`: acrescentam **somente** clip.transition_from={state:run,frames:[3 ou 7]}. A remoção desse campo reproduz estruturalmente cada JSON original inteiro; os SHA originais/adapters estão vinculados em provenance.json. PNG, rect, pivô, registros, intervalos e propostas CPU históricas não foram editados. `run_candidates02.py` revalida o diff exato e hashes antes dos gates.

Após a autorização, retake02 recebeu baseline fresco de **80 fontes antes de ambos os headless e GPU**, com cópias em source_snapshot/payload e conferência byte a byte depois. Os dois headless passaram antes de abrir a GPU exclusiva; as capturas sequenciais passaram sem erro/aviso ou perda de foco. `run_candidates.py` e seu baseline inicial não foram reescritos. O auditor de mídia foi derivado do pacote S aprovado, com mudanças limitadas a raiz/origens/rótulos, documentadas em media_derivation.json; ele foi criado depois do baseline e não é apresentado como fonte carregada pelo Godot.

`preparation.json` confere identidade literal de frames/PNG/crop/pivô/registro/intervalos das propostas em `assets/art/motion_v5/stop_north/diagnostic01/`. Entradas e adjacentes usam registro (0,2), **walk N4 conserva (0,4)** e idle usa (0,2). A diferença é autoral do clipe normal e não será corrigida por offset, bbox ou deslocamento do ator. O gate visual é a compressão até W4 e o assentamento de braços/cabeça, sem relançar passada ou trocar a roupa/identidade.

`run_candidates.py` reutiliza o **genérico inalterado** `tests/review_run_stop.gd`, aprovado nos pacotes S, com direção `up` e fonte exata 3/7. O contrato preserva entrada depois de outra pose real, calibração fracionária explícita por frequência, posição mundial imóvel durante a parada, cadências 30/60/144 com captura30fps, pausa, movimento, dash e transferência de mapa por API. Nenhum aceite S ou de recuperação do dash N é herdado.

O controlador preservou entrada depois de outra pose real, calibração fracionária explícita por frequência, posição mundial imóvel em toda atualização da parada, pausa e cancelamento por movimento lateral, dash e transferência de mapa por API. A câmera ainda se assenta no cenário; isso não é deslocamento mundial do ator. O menu da pausa oculta o corpo: o congelamento é comprovado por estado/fase/posição, não por enxergar pixels por trás do menu. A mudança de mapa não é prova de navegação até uma saída. Saves por processo/frequência são isolados, sem campanha pessoal.

Os PNGs pontuais outgoing/entry comprovam a entrada literal mesmo quando a captura30fps não amostra a última pose de corrida no filme. Em N3/144 a primeira pose filmada já tem fase0,0947; o PNG de entrada permanece fase0 exata. A maior discrepância acumulada da captura30fps é 4,167ms em144Hz, abaixo de um update de6,944ms. Nenhum quadro do PNG foi descartado na codificação.

Runtime, testes normais, manifestos, launcher e pacotes E/S permaneceram intocados. Não houve novos pixels, jobs, custo, exportação ou importação de arte. As outras seis entradas N não foram produzidas. A prova pertence a estas duas entradas e não herda aprovação do dash, do walk completo ou de S. O índice de conclusão inclui a tentativa inválida e retake02 separadamente, sem inventar um baseline global anterior.
