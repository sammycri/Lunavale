# AnimationReview — dezesseis entradas aceitas

21/10/2026. `./tools/play.ps1 -AnimationReview` inclui E0..7 e S0..7, **16/64**, com cobertura explícita no HUD. As outras 48 combinações permanecem abertas. A coordenação aceitou as seis últimas entradas S após provas individuais de controle e revisão visual; S4 usa exclusivamente a ponte direta, enquanto a proposta via R7 continua retida. Nenhuma parada foi publicada no catálogo normal.

Alteração isolada em `tests/playtest_animation.gd`: seis estados S na direção down, suas fontes exatas e contagem/texto para dezesseis. O progresso continua separado da campanha pessoal, F8 alterna em repouso e os clipes são montados somente na memória. Dash oito vistas e enxada inicial E/S/N permanecem no escopo anterior; picareta/minérios em revisão ficam fora desta sessão. Não houve edição de Main, renderer, física, PNGs ou manifestos normais.

Smokes headless e Windows passaram: título/prólogo por input, quatro eventos em cada execução, nenhum erro de entrada, dezesseis estados exatos E/S, restauração normal/candidato, fontes imutáveis e cena/áudio liberados. A janela gráfica foi encerrada após a execução; não houve exportação.

203 fontes foram congeladas **antes do headless** e comparadas aos snapshots/disco depois dos dois smokes, incluindo os 27 JSONs de candidatos, PNGs referenciados, scripts, catálogos e launcher. `sources_before_headless.json` registra o baseline real e cópias em `source_snapshot/payload`, com `.gdignore` no pai. `prior_launcher10.gd.txt` e relatórios latest anteriores preservam o estado de dez entradas; current10 e seus índices não foram reescritos. `project.godot` local permaneceu intacto. Os relatórios por backend, `result.json` e `index.json` encerram este pacote sem rebatizar provas anteriores.

Uma pré-coleta CPU inválida por leitura cp1252 de UTF-8 foi preservada em `preparation_attempt01_invalid/`. Corrigiu-se somente o encoding explícito do helper antes de coletar o baseline; nenhuma janela Godot ou smoke foi executado nessa tentativa.

Este smoke comprova montagem, isolamento e restauração. Não repete os aceites de arte/controlador, não exporta o jogo ou certifica aparelhos. Os aceites individuais das seis entradas novas estão em `../../e1_south_remaining6_input_20261021/`; E1 permanece aberta.
