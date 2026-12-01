# AnimationReview — dez entradas aceitas

21/10/2026. `./tools/play.ps1 -AnimationReview` inclui E0..7 e S3/S7, **10/64**, com cobertura explícita no HUD. As demais 54 entradas permanecem abertas. S3 foi adicionada apenas após o aceite da coordenação de sua proposta e da prova real; os dossiês S7/current9 permanecem congelados. Nenhuma parada parcial entrou no catálogo normal.

Alteração isolada em `tests/playtest_animation.gd`: um novo estado `run_stop_s3` na direção down, fonte 3, e atualização da contagem/texto para dez. Main, renderer, física, PNGs, candidatos e manifestos normais não foram alterados. A sessão continua montando dash 8 e enxada inicial E/S/N em memória, com F8 em repouso e progresso pessoal separado.

Smoke headless e Windows passaram: título/prólogo por input, quatro eventos em cada execução, nenhum erro de entrada, dez estados montados, restauração normal/candidato e cena/áudio liberados. Os 21 JSONs lidos pela sessão mantêm seus hashes. Antes do smoke Windows foram congeladas 37 fontes/proveniências e comparadas aos snapshots e ao disco depois; os JSONs coincidem também com os hashes anteriores do headless. O baseline ampliado foi coletado **depois do headless e antes do Windows**, sem inventar um before global para a primeira execução.

`sources_before_windows.json`, `result.json`, relatórios por backend e consoles guardam essa prova. `prior_launcher9.gd.txt` e `prior_latest_headless.json` preservam o launcher e o relatório latest anteriores; não se substituiu o dossiê current9. Os snapshots estão sob `source_snapshot/payload/`, com `.gdignore` no pai deste dossiê. O projeto local do usuário foi preservado.

Esta verificação comprova montagem/isolamento. Abertura Windows não é exportação, prova de aparelho, percurso de todas as paradas ou novo aceite de autoria. A cobertura vem dos pareceres específicos E/S; E1 permanece aberta. Os próximos seis estudos S são somente propostas CPU e não entram nesta sessão até seus próprios gates.
