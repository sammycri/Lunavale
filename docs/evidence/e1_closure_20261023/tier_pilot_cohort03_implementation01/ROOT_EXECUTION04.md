# Execução root — corte03 congelado

Somente após QA externa de fonte. Não foi executado pelo autor. Usar `source_handoff04.json` e `manifest_ready03` SHA `3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1`; HANDOFF03/draft não são o corte atual.

1. Pinar fontes/manifesto/coorte antes da execução. Criar dossier exclusivo para a rodada; guardar os três scripts atuais, manifesto e coorte, saídas nativas completas e exit codes. Não sobrescrever tentativa real que falhou. Em caso de falha, parar o próximo passo, preservar arquivos/resultados/console/pins e só então coordenar correção + nova revisão/rodada.
2. Dois parses headless, sem captura. O teste cobre loader/Source/Semantic/Renderer; o segundo cobre a bancada e sua herança.

```
--headless --path <projeto> --check-only --script res://tests/test_mining_tier_pilot_cohort.gd
--headless --path <projeto> --check-only --script res://tests/playtest_mining_tier_pilots.gd
```

3. TesteCPU focado em saída nova. Exigir exit0 e console sem ERROR; ler `result.json` além do exit. As17recusas devem registrar o motivo esperado e não retornar entries anteriores.

```
--headless --path <projeto> --script res://tests/test_mining_tier_pilot_cohort.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1 --baseline=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_pending02.json --baseline-sha=a3adbc237faa33be2b4b275cbe8d68c63fc00a80becfc56ee3e080cffd9736f5 --output=res://test-results/tier_pilot_cohort03_CPU01
```

4. CLI validate da bancada, separada e com console preservado. Conferir12painéis/60keys; número de pins deve ser reportado, não fixado em55. Os refs novos acrescentam coorte/receitas/recibo.

```
--headless --path <projeto> --script res://tests/playtest_mining_tier_pilots.gd -- --manifest=res://docs/evidence/e1_closure_20261023/tier_pilot_composition01/manifest_ready03.json --manifest-sha=3ed0c638d09954be11d0c6bb19a6da13dc81d31ec73acda12e087472c876bcd1 --validate-only
```

5. Depois de parse/testeCPU/validate limpos e fonteQA favorável, usar a captura gráfica de HANDOFF04 em output novo `tier_pilot_composition03_control_GPU01`. Conferir73frames/36pares, readback pré-encoder, foco amostrado, hashes e snapshots atuais. Comparação externa com GPU02:12painéis completos `y<735` e controles735–767 devem permanecer pixel-a-pixel iguais por estado/ciclo. A única região alterável é o rodapé; excluir somente a reserva de rodapé `y>=768`, e ler o novo rodapé explicitamente no viewport960×800. Não deslocar crops para ajustar equivalência. Se houver pixel diferente fora dessa região, preservar e diagnosticar antes de aceitar. Layout/artístico novo não é aceito por contagem.

As futuras fontes02 são outra coorte e outro gate de bytes; este teste usa somente os nove PNGs01 reais. Nenhum resultado desta rodada expande o aceite material, Main,8×4 ou publicação.
