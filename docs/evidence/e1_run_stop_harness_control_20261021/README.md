# Harness de parada por direção — controle E/7

21/10/2026. `tests/review_run_stop.gd` parametriza a vista e preserva o harness E histórico. Esta prova usa a candidata E/7 já aceita, sem alterar seus metadados/fontes. **331 verificações headless passaram**, sem falhas, 29 fontes estáveis e snapshots exatos.

A prova percorre título/prólogo, atinge a pose real por teclado, solta, mantém a posição durante assentamento e exerce pausa/interrupções em30/60/144atualizações. O dataset continua somente na memória do teste, sem publicação. O índice de soltura não pode selecionar outra fase ou direção. Não houve GPU nesta rodada.

É um controle técnico para a bancada reutilizável; não aprova nenhuma fonte S, gesto novo, imagem, diversão ou dispositivo. S/7 permanece retida em sua primeira tentativa. Nenhum script normal ou catálogo do jogo foi alterado por este harness, e a regressão integral51 anterior não é reapresentada como teste desta adição.
