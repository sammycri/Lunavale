# Captura visual de mineração — integração independente Main

21/10/2026. **Attempt03 passou 73 verificações**, sem erros/avisos do motor, com 19 fontes iguais antes/snapshot/depois e liberação de cena/áudio. É integração lógica com texturas opacas sintéticas e metadados declarados; não aprova corpo, anatomia, gesto, input humano, Canvas/GPU, plataforma ou publicação.

O teste novo `tests/test_mining_visual_integration.gd` usa Main real com save override exclusivo. O probe externo `tests/mining_visual_integration_main.gd` apenas conta a seleção da rota sem desenhar; a preparação geométrica e o pacote de mundo continuam usando os resolvedores reais. As texturas são ImageTexture em memória, resolvidas pelo cache ArtLibrary por Callable; nenhuma arte foi produzida ou colocada no disco.

Cobertura significativa: recusa atômica antes de sequence/timers/intent/holder/energia em flag inválida, tier ausente, view ausente, âncora incompatível, textura indisponível, registro inválido e revisão de trajetória errada; seleção explícita pending/preview; tier copper capturado sem fallback starter; reload/remoção/mutação do catálogo; cópia pública e reconfiguração incapazes de alterar o holder; Main.draw_character e pacote de mundo usando a rota/gear congelados; preparo sem custo/dano, pausa, contato único com custo/força capturados e recuperação sobrevivendo ao consumo do pending em 30/60/144; limpeza no fim, mapa, título e cancelamento; compatibilidade com flag ausente/false, família ausente e enxada.

Todas as fixtures da rodada final passam por `JSON.stringify`/`JSON.parse_string` default, e o teste verifica que revision chegou como float integral. As imagens sintéticas, sockets e curva servem ao contrato, não à alegação de mãos desenhadas ou movimento bem feito. A posição inicial é calibração explícita, sem caminhada reivindicada; os updates chamam Main diretamente. A prova de sobrevivência aplica dano real a um recurso de 8 HP, sem exauri-lo ou testar recompensa. A arte antiga não recebe aceite por esse teste.

Histórico preservado:

- `attempt01`: inválida antes dos checks, por herança de Main em classe interna compilada antes do autoload Game. Processo interrompido; log e teste original arquivados. Corrigiu-se apenas o probe para carregamento em `_run`.
- `attempt02`: 71 PASS sobre fixture com ints em memória; dez fontes arquivadas imediatamente depois, correspondentes aos hashes antes/depois do relatório. Não cobre o caminho numérico do JSON e não substitui a rodada final.
- `attempt03`: 73 PASS sobre helper final, roundtrip JSON e guarda write-once. Baseline/snapshot **anteriores à execução**, 19 fontes. `run_review.py` recusa diretório existente; `audit.json`, `result.json` e console limpo são os resultados finais.

Os defeitos de inteiros JSON e de comparação textual dos ângulos foram encontrados/documentados pela coordenação/autoria em dossiês próprios, corrigidos antes de attempt03. A revisão independente está em `independent_review.md`. Nenhum runtime foi editado por QA; nenhuma suite integral foi repetida para este fechamento. A regressão53 será registrada pela coordenação após sua própria conclusão, sem inferir verde destes 73 checks.
