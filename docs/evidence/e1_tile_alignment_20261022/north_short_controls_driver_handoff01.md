# Controles após a matriz N short

Preparado e não executado: `.local-checkpoints/run_north_projection_short_controls01.py`, SHA `efbb2965a6374bbe0500f7770966e26437b916641aa58c5d9deac45dae931a92`, AST válido. Somente o root executa Godot. O perfil é `profile_short_pending02.json` SHA `0433d27cae29361886fe755efa2c8d5522c50fb6b95aa5a7a9f2dae9d128b1fb`, com 45 fontes/68 definições.

O driver exige um **parecer independente posterior à matriz**, path/SHA explícitos, `diagnostic_only` booleano e referências diretas aos dois receipts nativos completos: `north_projection_short_matrix_logic02_jobs.json` e `north_projection_short_matrix_capture01_jobs.json`. Logic02 é a continuação escolhida pelo root, com stone01 herdado e labels `_logic01`; o receipt lógico01 interrompido permanece histórico. Nenhum receipt ativo, parcial ou com outro perfil satisfaz o gate.

Para `diagnostic_only=true`, as permissões de execução são `approved_for_diagnostic_large_controls=true` ou `approved_for_diagnostic_rate_smoke=true`, conforme a etapa. A permissão diagnóstica de matriz não autoriza controles. Para `diagnostic_only=false`, usam-se os campos separados `approved_for_large_controls` ou `approved_for_rate_smoke`. O estado diagnóstico é propagado literalmente ao receipt e a cada job; `artistic_acceptance=false` e `publication=false` permanecem sempre. Terminar a execução não altera esses valores.

O stage `logic` ou `capture` chama os canônicos existentes completos: 2×2 take02, 2×1 take01 e 1×2 take02; **12+10+10 casos**, starter60, dois ciclos, IDs e contagens exatos, 96+4+4 consultas independentes e as três provas de depleção/navegação da mina. Não cria subclasses, reduz perímetro ou acrescenta filtros. Capture exige 2.816 frames e os 88 de cada caso. A lógica mantém seu próprio receipt; o root decide se é necessária após examinar a matriz.

O stage `smoke` executa exclusivamente N (`up`), starter, pedra, 30/144 Hz, vazio/minério, dois catálogos: **oito casos**. As quantidades de frames são medidas nativamente por taxa, sem impor 88, interpolar ou alterar tempo. Cada resultado deve ter perfil/catálogo/IDs/ciclos corretos, checks inteiros positivos, zero falhas, hashes estáveis e soma exata de frames por caso. Os checks reais e seus logs ficam pinados no receipt, sem inventar contadores prévios.

Os helpers, variantes, harnesses e queries vêm dos drivers cleanup03 congelados, preservados por SHA. O driver congela fontes, runtime, catálogo normal/geometry/PNG, projeto, pointer, parecer e entradas das duas matrizes. Receipt temporário com criação exclusiva e substituição atômica; destinos parciais e interrupções são preservados e impedem retry silencioso.

Comandos futuros, apenas após o root autorizar o parecer real:

```powershell
$miningEngine = (Get-Command 'Godot_v4*console.exe' | Select-Object -First 1).Source
$shortSha = '0433d27cae29361886fe755efa2c8d5522c50fb6b95aa5a7a9f2dae9d128b1fb'
python .local-checkpoints/run_north_projection_short_controls01.py --engine $miningEngine --profile-sha $shortSha --matrix-qa <parecer-real-posterior> --matrix-qa-sha <sha-real> --stage capture
# --stage logic, se necessário; --stage smoke, com a permissão específica.
```

Receipts novos: `north_projection_short_large_{logic|capture}01_jobs.json` e `north_projection_short_rate_smoke01_jobs.json`. Labels grandes `north_projection_short_large{2x2|2x1|1x2}_{logic01|capture01}`; smoke `north_projection_short_{registered|normal}_rate_smoke01`. Destinos sob `test-results/tile-resource-20261022/`. Esta preparação não toca artes, pointer, jogo normal, testes canônicos ou backlog; não prepara promoção/publicação.
