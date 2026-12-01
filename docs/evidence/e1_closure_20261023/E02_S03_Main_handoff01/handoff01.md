# Main focal E02 e S03 — proposta mínima

E02 pode usar **sem alteração** `tests/capture_directional_human_main_v2.gd`. S03 não pode: duas listas explícitas do bootstrap/adapter genéricos excluem `down`; o reader já valida S, seus cinco tempos e190ms. O capturador S antigo também não serve diretamente: fixa fixture/gate/output antigos. Não reutilizar aceite anterior.

Para S, recomendo três sucessores literais em arquivos novos, após autorização da root, sem um renderer/reader novo:

- `tests/fixtures/directional_human_playtest_main_v2.gd`: cópia do adapter genérico atual, apenas `down` adicionado a `REVIEW_DIRECTIONS`.
- `tests/playtest_directional_human_main_v2.gd`: cópia do bootstrap atual, apenas `down` em `ALLOWED_VIEWS`, caminho do novo adapter no `load` e índice `frozen` atualizado para os próprios sucessores. Todos os guards do gate, SHA, dataset, fontes e save continuam literais.
- `tests/capture_directional_human_main_v3.gd`: cópia do capturador v2, `extends` para o bootstrap sucessor e caminho próprio em `frozen`; foco, quatro casos, real input,88PNG/caso, readback e teardown intactos. Sem nova semântica de mineração.

A generalização já trata tempo via fixture, direção via Work/Grid, partição pelos planos efetivos e `source_mode` como `isolated_<direction>_starter_review`. Assim S usará `isolated_down_starter_review`, não o texto legado `isolated_south...`; é identidade da bancada, não troca de dataset/arte. A exclusão de outras direções/tiers continua por `_north_selected`; a negativa UP é diferente de E/S e permanece válida.

## Pré-condições e contraprovas

1. Esperar os gates independentes finais E02/S03: direction/tier exatos, fixture SHA exato, `approved_for_isolated_Main_playtest=true`, refs existentes e diretas à fixture. Os hashes ainda não existiam nesta entrega; **não há gate substituto neste dossier**.
2. Recalcular bytes do `proposal01.json` e dos pins de baseline. E fixture8716a46b…; S38e891ce…. PNGs não precisam de importação para DirectionSource (ele decodifica bytes), mas autoloads/produção normal e respectivos imports já existentes devem estar íntegros.
3. Para S, revisar o delta dos três sucessores independentemente antes de root parse/execução. Fixtures, Renderer, DirectionSource, corpos, rig, contato canônico, clocks, catálogos e ponteiro normal não mudam.
4. Parse dos scripts pela root e negativas reais: gate antigo contra fixture nova, SHA alterado, gate de direção trocada, falta de ref direta/flag falsa, fonte alterada, output existente. Não foram executadas pelo autor; nenhum resultado é presumido.
5. Execução gráfica serial, desktop livre, progresso exclusivo sem override prévio; confirmar save/preferences isolados, liberação de inputs, restore e teardown. Qualquer perda de foco invalida a coorte; preservar tentativa parcial.

## Comandos propostos (não executados)

Executável conhecido: `C:\Users\Sammy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`. Usar o executável verificado da sessão root. Argumentos abaixo são um vetor, não string concatenada. Substituir apenas os dois pins QA **depois** do parecer real, nunca pelos gates anteriores.

```powershell
$taskEngine = 'C:\Users\Sammy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$taskArgsE = @('--path', 'C:\Users\Sammy\Documents\ChatGPT\Lunavale Game',
  '--script', 'res://tests/capture_directional_human_main_v2.gd', '--',
  '--review-fixture=res://assets/art/action_v6/mining_east_physical_repair01/fixture_pending02.json',
  '--review-fixture-sha=8716a46bb58d4cdd54b3769059d86764fd73064b22b6c3c52d83d217a3e77c5d',
  '--review-qa=res://docs/evidence/e1_closure_20261023/E_physical_cycle02_qa/review01.json',
  '--review-qa-sha=<PIN_REAL_QA_E02>', '--evidence-root=res://test-results/E_physical02_Main01')
# & $taskEngine @taskArgsE  # root, após gate final e janela livre
$taskArgsS = @('--path', 'C:\Users\Sammy\Documents\ChatGPT\Lunavale Game',
  '--script', 'res://tests/capture_directional_human_main_v3.gd', '--',
  '--review-fixture=res://assets/art/action_v6/mining_south_physical_repair01/fixture_pending03.json',
  '--review-fixture-sha=38e891ce44961c89846d28666fceec4b8da4988fe4faa10a45e51f7384e5707b',
  '--review-qa=res://docs/evidence/e1_closure_20261023/S_physical_cycle03_qa/review01.json',
  '--review-qa-sha=<PIN_REAL_QA_S03>', '--evidence-root=res://test-results/S_physical03_Main01')
# & $taskEngine @taskArgsS  # depende também dos três sucessores aprovados
```

Resultado esperado por direção:4casos (normal/registered × vazio/minério),2ciclos60Hz por caso,352PNG originais,960×540. E140ms é observado em150ms; S190ms em200ms;475ms encerra no tick29/483,333ms. Aproximação física até primeira colisão, sem reposicionar jogador/alvo durante o golpe. HP20→19→18 e energia100→96→92 no minério; vazio sem custo/hit. O run técnico não aceita automaticamente a aparência do contato, a família8vistas, tiers nem publicação.

Nenhum código, fixture, gate, PNG, serviço ou motor foi modificado/executado nesta entrega.
