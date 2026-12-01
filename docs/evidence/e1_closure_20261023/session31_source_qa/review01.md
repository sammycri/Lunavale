# Sessão31 — QA independente da fonte

23/10/2026. **Favorável somente a parse e smokes da sessão31 pela coordenação.** Fonte `tests/playtest_animation.gd` SHA `0774fa3c3e6b6b7feffc4c8e93af8081ffd59ac090a2bf3f6d22950f1dbb0234`. Ainda não há aceite da execução da sessão nesta QA.

A auditoria independente executou **130 verificações sem falhas**. Comparei com o snapshot próprio da sessão30 `c6142dd0…`: as 30 definições permanecem iguais; seus candidatos e clips conferem com o recibo anterior preservado pelo autor. Somente `run_stop_w3`, direção left e índice3, foi acrescentado. Li o diff integral e o testemunho de reconstrução do autor, sem executá-lo nem tratá-lo como QA independente. As funções `_initialize`, `_read`, `_install`, `_verify_options`, `_start` e `_can_switch` permanecem literais; o delta de comportamento limita-se ao guard do novo stop, UI e contagem/relato do smoke.

A entrada nova fixa candidata `243e5a5e…` e gate focal `75cc0c58…`. O guard confere hash e escopo do gate, singleton de índice3, direção e caminho, cinco frames/PNGs únicos e hashes dos PNGs. `ResourceLoader.exists` é exigido antes de construir Main e configurar o save. Os sidecars `.import` existem; isso é inspeção estática e não prova carregamento de textura sem erro. A coordenação ainda precisa conferir console e smokes, evitando repetir a tentativa Run3 inicial com lógica aprovada e loader ausente.

A interface e o campo `stop_coverage` agora derivam do tamanho carregado, eliminando o antigo literal `28/64`; o smoke exige 31 definições. A instalação continua só em memória e os quatro catálogos normais mantêm seus hashes. A restauração normal/candidato, save separado, verificação de fontes ao final, liberação de cena/áudio e limpeza de override permanecem no fluxo anterior.

O guard F8 em repouso e sua interface foram revistos no código. **O smoke não pressiona F8**: chama `_install` diretamente para a alternância de catálogos. Nova história/Abrir a porta continuam pelo Driver de input real. Portanto um smoke futuro pode comprovar essas restaurações e o arranque, mas não deve ser descrito como execução real da tecla F8, nem como nova reprodução de todos os 31 stops.

Este gate não reabre a arte de Run3 nem aprova outra entrada W. Run0 permanece retido. Não há alteração de catálogo normal ou autorização de publicação. Próximo passo: parse e smokes headless/Windows sob a fonte pinada, seguida de QA dos resultados e consoles.
