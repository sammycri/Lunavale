# Integração retomada: drivers congelados e linhagem

22/10/2026. Auditoria analítica, sem motor ou publicação. A base é o perfil pending `59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec`, com 45 fontes e 68 definições de equipamento. O root executa Godot e coordena as janelas. Os produtores abaixo foram lidos e passaram por `ast.parse`; isso não é execução das provas nem aceite artístico.

| Produtor | SHA-256 |
| --- | --- |
| `.local-checkpoints/run_ne_cleanup03_affected_matrix01.py` | `d958da0db01b24c5608feb886f71009ed8615194296d2c7d85994c0d399ebeeb` |
| `.local-checkpoints/run_ne_cleanup03_large_controls01.py` | `782787104a080831c37b5c21f9da01d416908c17207e6121346ca7be3562f693` |
| `.local-checkpoints/run_ne_cleanup03_rate_smoke01.py` | `fa42fca8e418577900e572cf95191a38f0ae5c0900b97aa33c43949a81348d44` |
| `assemble_ne_cleanup03_matrix01.py` | `266893ea73bec3b97229469f833e0a4b098f2a76dabd8f9abe684a081a07f1b2` |

Os drivers mantêm as entradas congeladas, usam os harnesses existentes e recusam destinos existentes. O smoke fixa o SHA do helper grande antes de importá-lo; ambos têm `main` protegido. A montagem de análise verifica conclusão do catálogo selecionado antes de abrir relatórios ou PNGs, mantém os originais 960×540/RGBA e confere seus pixels contra o readback nativo, crops fixos e células dos boards. Ela pode completar `registered` e `normal` separadamente, conservando o primeiro catálogo concluído. Não abrir um recibo ativo ou falho.

O estático real `qa_NE_cleanup03_static_review.json`, SHA `d7fbdc183a04fbc7873848bc191f2b8faf0b5d97053355b1101b4c22d126c213`, declara `approved_for_Main_pilot=true`. O parecer Main real `qa_NE_cleanup03_Main_review.json`, SHA `694cc3821c3ef5b6b274147e13f8d2b6311c8b2b2f6e2c0a409e6139ae3c4187`, declara `approved_focal_Main=true` e `approved_for_affected_matrix=true`. Ambos identificam o perfil 59858. O Main mantém `approved_for_large_controls=false`, `approved_for_rate_smoke=false`, `approved_family=false` e `approved_publication=false`.

Comandos dos produtores auditados, para o root e respeitando seus gates:

```powershell
$miningEngine = (Get-Command 'Godot_v4*console.exe' | Select-Object -First 1).Source
$candidateSha = '59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec'
$staticQa = 'docs/evidence/e1_tile_alignment_20261022/qa_NE_cleanup03_static_review.json'
$staticSha = 'd7fbdc183a04fbc7873848bc191f2b8faf0b5d97053355b1101b4c22d126c213'
$mainQa = 'docs/evidence/e1_tile_alignment_20261022/qa_NE_cleanup03_Main_review.json'
$mainSha = '694cc3821c3ef5b6b274147e13f8d2b6311c8b2b2f6e2c0a409e6139ae3c4187'
# Uma combinação por invocação; a ordem serial foi assumida pelo wrapper do root.
python .local-checkpoints/run_ne_cleanup03_affected_matrix01.py --engine $miningEngine --profile-sha $candidateSha --mode registered --stage logic --static-qa $staticQa --static-qa-sha $staticSha --main-qa $mainQa --main-qa-sha $mainSha
# Modos possíveis: registered|normal; etapas: logic|capture.
# Não repetir jobs já iniciados pelo wrapper run_ne_cleanup03_matrix_batch01.py.

# Somente após o root confirmar o receipt capture do catálogo concluído:
python docs/evidence/e1_tile_alignment_20261022/assemble_ne_cleanup03_matrix01.py --mode registered
# Depois, --mode normal; --mode all exige os dois receipts concluídos.
```

Os controles grandes exigem um futuro parecer combinado passado por `--matrix-qa` e `--matrix-qa-sha`, com o mesmo perfil e `approved_for_large_controls=true`. O smoke exige explicitamente `approved_for_rate_smoke=true`. Sem esses pareceres reais, não invocar os comandos seguintes. Os placeholders não são aceites:

```powershell
python .local-checkpoints/run_ne_cleanup03_large_controls01.py --engine $miningEngine --profile-sha $candidateSha --matrix-qa <parecer-real> --matrix-qa-sha <sha-real> --stage logic
# Depois --stage capture, somente após seus controles/gates.
python .local-checkpoints/run_ne_cleanup03_rate_smoke01.py --engine $miningEngine --profile-sha $candidateSha --matrix-qa <parecer-real> --matrix-qa-sha <sha-real>
```

A prova literal por direção está em `cleanup03_direction_lineage_audit01.json`, SHA `efb9e2252d31fc96eea75a0d181f8235c6b17739b6319ff4d204c52a69779840`. O produtor `audit_cleanup03_direction_lineage01.py` verifica objetos completos: cinco vistas aprovadas de ee1f, N de ff618, NW de de239 e NE de 59858; equipamentos por direção e tier; PNGs e índices; layers, sockets, ferramentas e relógios. A classificação de equipamentos escolhe primeiro as diagonais para impedir que `up_` inclua indevidamente `up_left_` e `up_right_`.

Snapshots de runtime/harness nos receipts N/NW/NE continuam byte-exatos para seus arquivos registrados. A comparação ampla com o Full05 histórico encontra 436 de 437 arquivos literais; a exceção é `tests/test_large_stone_2x2_flow.gd`. Essa diferença está exposta no JSON e exige o controle grande atual; não se afirma igualdade total do conjunto antigo. A identidade dos dados permite vincular evidências pelo perfil/direção/arquivos exatos, mas não cria aceite visual, aprovação de família ou autorização de publicação.
