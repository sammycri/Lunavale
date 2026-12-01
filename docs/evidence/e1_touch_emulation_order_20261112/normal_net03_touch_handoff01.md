# Correção de toque na cena normal com rede03

A correção privada já comprovou que o MouseDown emulado pode preceder o ScreenTouch. O próximo ensaio carrega `scenes/main.tscn` com o adaptador corrigido e os ponteiros de vara e rede aprovados. A espada usa a implementação legada da cena normal. [Prova privada anterior](native_review01.json)

## Fontes para o ensaio

| Fonte | SHA-256 |
| --- | --- |
| Main normal `scripts/main.gd` | `514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa` |
| Adaptador atual `scripts/touch_controls.gd` | `fd781b80fcc9530b2db8a76fffce70ce5570c28c7978b77d4c6ace844bc31124` |
| [Patch de toque](touch_controls_proposal01.patch) | `03baa19f995dd8c77501575d6c0a8341e67c4c6d548e87040573a9e3fcbde072` |
| [Adaptador candidato](touch_controls_candidate01.gd.txt) | `4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c` |
| [Bancada da cena normal](../../../tests/test_touch_emulation_normal_net03.gd.txt) | `02e6ea031b60acc5c978ebdb09ae1bd2ac7891e00babe981aee05468bcee4351` |
| Ponteiro da vara `assets/art/rod_actions_v1/publication.json` | `c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7` |
| Ponteiro da rede03 `assets/art/net_actions_v1/publication.json` | `3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de` |
| Perfil da rede03 `assets/art/net_actions_v1/vertical_retake_candidate03.json` | `83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6` |
| [Manifesto das cinco suítes e do fixture da rede03](../e1_net_retake_release_20261112/regression_sources03.json) | `8e68fb9b956596f18306a7cbab1b8b215e17bdfdff6ab25cc96821d508f8e610` |

O [recibo de montagem](normal_net03_touch_rehearsal_sources01.json) registra que a aplicação em memória do patch produziu os bytes candidatos e que a inversão recupera o adaptador anterior.

## Ensaio após a publicação da rede03

1. Aguardar o fim da transação da rede03. Conferir a publicação independente da rede, o Main e os ponteiros acima, a ausência do ponteiro experimental da espada e de `test-results/net_retake03_publication.lock`. A presença temporária do hash da rede durante uma transação não prova publicação.
2. Em uma cópia isolada do projeto, preservar os hashes de Main, projeto e ambos os ponteiros. Guardar os bytes do adaptador atual e usar os bytes do candidato em `scripts/touch_controls.gd`. Materializar a bancada somente na cópia como `tests/test_touch_emulation_normal_net03.gd`. Manter relatórios fixos antigos fora da cópia ou em um arquivo separado.
3. Na raiz dessa cópia, rodar os dois modos. O segundo usa a janela nativa em foco.

```powershell
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_touch_emulation_normal_net03.gd --mode headless --timeout 120 --output res://test-results/e1_touch_normal_net03/headless01
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_touch_emulation_normal_net03.gd --mode gpu --timeout 120 --output res://test-results/e1_touch_normal_net03/gpu01
```

Conferir `native/report01.json` e os três PNGs nativos. A bancada precisa observar o MouseDown emulado antes do ScreenTouch, sem passagem por `_unhandled_input`, e verificar joystick sem custo, golpe sul único ao usar, soltura sem repetição, mira leste com mouse comum e soltura das ações ao pausar. O relatório também confirma a seleção normal da rede03 com 88 texturas e o isolamento do progresso.

4. Na mesma cópia com o adaptador candidato, rodar em sequência os cinco scripts do manifesto, com `--headless --path` apontando para a cópia e `--script` apontando para o `source` de cada entrada. O worker original usa o mesmo comando sem argumentos adicionais nessas cinco posições. Conferir o SHA-256 de cada fonte e do fixture antes e depois, salvar saída e código de retorno em pasta própria e recolher os quatro relatórios produzidos nesta execução.

| Posição zero-based | Fonte executada | Saída a preservar |
| --- | --- | --- |
| 52 | `test_motion_runstop64_net03.gd` | `test-results/motion_report_runstop64_net01.json` |
| 58 | `test_touch_input_flow_net03.gd` | `test-results/touch_input_flow_net01.json` |
| 65 | `test_integration_net03.gd` | Log e código de retorno |
| 67 | `test_tools_input_flow_net03.gd` | `test-results/tools_input_flow_net01.json` |
| 68 | `test_net_contact_opening03.gd` | `test-results/net_contact_opening01.json` |

Aplicar aos quatro relatórios os mesmos oráculos de `verify_net_report`, incluindo os 42 contatos, os 12 casos em movimento e as observações de abertura da rede nas suítes de toque e ferramentas. No relatório de toque, exigir `source_before == source_after`, com o Main `514a4e22…` e o adaptador `4b791647…`. Essa suíte injeta mouse depois do toque, por isso a bancada de emulação automática cobre a ordem complementar. [Worker e oráculos da rede03](../e1_net_retake_release_20261112/run_legacy84_net_candidate03.py)

## Pins da bateria completa

`--only-net` no worker da rede03 filtra as cinco execuções depois de `plan()`. Esse plano verifica todos os quatro bridges herdados e recusa o adaptador candidato já em `rod.verify_bridge`, antes de verificar o bridge da rede. A mensagem esperada é `Preserved dependency changed: res://scripts/touch_controls.gd`.

| Freeze histórico da vara e da rede | Sucessor executado na rede03 |
| --- | --- |
| `regression84_freeze_02.json` e `net_regression84_freeze_02.json` | `test_seed_family8_normal_water02_net84_bridge01.gd` |
| `regression84_freeze_04.json` e `net_regression84_freeze_04.json` | `test_watering_family32_normal01_net84_bridge01.gd` |

Ambos os pares fixam `fd781b80…` para o toque. Os freezes 01 e 03 prescindem desse pin. A suíte `test_touch_input_flow_net03.gd` mede o hash ativo antes e depois. O plano integral pós-toque precisa de dois novos freezes com o toque `4b791647…`, seus dois leitores que apontem para os novos freezes e um sucessor do worker que preserve a identidade e os hashes históricos, sem exigir que a dependência histórica seja também a dependência ativa. Para esses dois caminhos, validar os artefatos históricos pelo SHA, a transformação exata do freeze e o conteúdo ativo contra o pin novo. Os demais consumidores podem continuar no caminho original. A execução dos cinco scripts isolados oferece prova focal e deixa a bateria integral 84/31 para esse sucessor.

## Encerramento e reversão

Arquivar os relatórios e os logs e verificar os hashes da cópia ao final. Em um ensaio local com substituição controlada, recuperar primeiro o adaptador `fd781b80…`, remover somente a bancada materializada para o ensaio e restaurar os quatro relatórios fixos aos bytes ou à ausência anterior. A publicação da rede03 é independente e seu ponteiro deve conservar `3723cd9f…`. Só considerar a ativação do toque no jogo normal depois da evidência focal e da bateria integral com o adaptador candidato.

A bancada registra eventos injetados pelo Godot na cena normal. Android, iOS e navegador ainda precisam de verificação em dispositivo.


## Validação executada da cena normal

A coordenação executou o ensaio focal com o adaptador candidato. Passaram 20 verificações sem janela e 27 com janela, incluindo três imagens originais e a ordem do MouseDown emulado antes do ScreenTouch. As cinco suítes da rede03 também passaram. O recibo registra a restauração do adaptador anterior e dos 31 alvos protegidos. [Recibo focal](../../../test-results/e1_touch_normal_net03_tx01/touch_transaction01.json)

O sucessor da bateria integral já passou a comparação estática com v12. Preserva 82 fontes de execução e os 31 alvos protegidos. O ensaio integral e a troca do seletor padrão seguem o [roteiro da proposta inativa](touch_default_proposal01.md).


A bateria candidata passou as 84 suítes e restaurou os 31 relatórios protegidos. O adaptador entrou no jogo normal junto ao encaminhamento do comando de testes. O preflight do comando padrão verificou a seleção instalada e o reteste gráfico da cena normal passou 27 verificações com três imagens. [Recibo](local_touch_release01.json) · [Relatórios originais](local_touch_release01.zip)
