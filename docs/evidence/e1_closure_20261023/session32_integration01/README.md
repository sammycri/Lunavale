# Sessão de revisão32 — somente W2

Entrega de fonte para **QA externa antes de parse/smoke pela coordenação**. Nenhuma Godot, desktop, arte, publicação ou catálogo normal executado/alterado nesta integração.

O snapshot31 preserva exatamente SHA`17b95810c49b668aeff004db229e1a687250668af11085fe78b16c96915d3f77`. `source31_to32.diff` registra o delta. `witness01.py/json` verificou148 condições, zero falhas, incluindo as31 definições antigas e suas linhas literais (desconsiderando apenas a vírgula necessária após W3), oito dashes, três enxadas e os blocos de instalação/restauração e CLI de verificação intocados.

Única entrada nova: `run_stop_w2`, direção`left`, origem real2, candidata`Run2_W0_interpolation_proposal01/candidate.json` SHAd5ba9efa… e gate temporal independente`Run2_AI_controller01_qa/review01.json` SHA01a0efb7…. O gate aceita somente Run2 e não herda Run3. O formato tem seis poses/235ms e seis PNGs distintos. As outras31 paradas permanecem iguais; W3 continua com cinco fontes e seu gate próprio.

A validação gated agora usa `frame_count` explícito da definição, default5 para W3 e6 para W2, e exige exatamente essa quantidade de fontes únicas. Confere candidata, gate, origem declarada e os seis PNGs/importações durante `_prepare`, antes de construir Main ou criar o save de revisão. O predicado escalar `_matches_stop_source` existente aceita números JSON finitos/integralmente exatos e compara cada fonte individualmente: tanto `[2.0]` quanto índice inteiro2 representam o mesmo valor; fração/NaN/INF/bool não passam. Não se compara ArrayFloat a ArrayInt, não se arredonda e não se faz roundtrip por JSON.stringify para validar fases.

UI declara W2/3 e cobertura dinâmica32/64; smoke exige32 estados. O relatório existente fornece `stop_count:32`, `stop_coverage:32/64`, as32 chaves e todos os hashes conferidos. Esses valores ainda precisam ser observados no teste real; o witness é de fonte. F8 mantém instalação/restauração em repouso e os negativos normais existentes; `--verify-output` opcional mantém as recusas por path/duplicata/sobrescrita e compatibilidade do default.

Comandos somente após QA externa, com output novo em cada repetição:

```text
<godot> --headless --path . --check-only --script res://tests/playtest_animation.gd
<godot> --headless --path . --script res://tests/playtest_animation.gd -- --verify-session --verify-output=res://test-results/animation_review32_headless01/report01.json
<godot> --path . --script res://tests/playtest_animation.gd -- --verify-session --verify-output=res://test-results/animation_review32_GPU01/report01.json
```

O último é smoke gráfico de startup/restauração, não repetição do gate temporal completo de Run2. A sessão continua separada, sem mudar `tools/play.ps1`, pointer de mineração, reader de produção, Main ou catálogos. Nada nesta integração promove a família completa, as outras32 origens ausentes ou o jogo normal.
