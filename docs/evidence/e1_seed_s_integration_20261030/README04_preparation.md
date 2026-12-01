# Semear S — preparação04, ainda sem freeze final

Corrige o grão sem estoque observado na revisão03. Body02 recebe um booleano capturado;false omite somente grão segurado e voo. As três camadas do corpo, PNGs, quadros, canvas, pivô, densidade e relógios são literais. O valor vem da espécie em `pending.seed_id` e sua contagem antes de `super.begin_tool_action`, armazenado somente se o começo nativo tiver sucesso com a sequência real. Tentativa recusada preserva a captura anterior. Nada é reservado ou consumido pela apresentação.

A última semente consumida nativamente aos160ms mantém o voo original até250ms porque a presença permanece congelada. O próximo gesto com estoque0 mostra o mesmo corpo livre sem grão. Slot/espécie atuais não alteram a captura; cancelamento limpa o contexto.

O segundo ajuste espera o novo hook normal `draw_crop(plot,cell,at)` que a coordenação prepara. O override02 omite apenas a nova muda da célula/espécie/região/seq desta ação, comestoque capturado e `planted_before=false`, depois do evento nativo e antes de o mesmo grão chegar ao solo. Todas as outras mudas e as preexistentes delegam. Pausa congela a phase nativa; cancelamento/mapa/título liberam a planta lógica imediatamente para o desenho normal. Não há mudança de Game, plantio/custo160ms, voo160–250ms ou cópia deMain._draw.

O harness04 conserva os24 casos e sete grupos anteriores, acrescentando um oitavo para última-semente→estoque0, tentativa recusada antes/depois da depleção, pausa pós-contato, muda vizinha preexistente e o gesto seguinte semgrão. O novo grupo também salva viewport original por update na execuçãoGPU. Asserções por quadro verificam presença congelada, número exato de comandos de corpo/VFX e adiamento exclusivo da nova muda. A tabela antiga dephase/chaves, energia e efeitos permanece intacta.

Arquivos03 e freeze48 histórico permanecem preservados. Não execute nem compile04 ainda: o método base draw_crop ainda depende da alteração central, e o freeze final aguarda o pin da revisão03 e o novo hash legítimo deMain. Nenhuma engine executada pelo autor.
