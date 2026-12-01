# BL-013.01 — divergência gráfica do toque e correção

Em 20/10/2026, a execução gráfica do mesmo teste integrado contradisse o resultado headless anteriormente preservado em `2026-10-20_e1_functional_regressions_r3.json`. A falha foi reproduzida, localizada no despacho reentrante de eventos e corrigida no adaptador de toque. O resultado anterior continua histórico; não certificava esse caminho no backend Windows.

O [resumo durável](2026-10-20_e1_touch_dispatch.json) contém falhas originais, hashes, resultados do teste mínimo e sequências selecionadas antes/depois. Os arquivos volumosos de rastreamento ficam em `test-results/`, ignorado pelo Git.

## Evidência e causa

| Execução | Verificações | Eventos de toque/mouse | Resultado |
|---|---:|---:|---|
| Fluxo original, headless | 83 | 180 | PASS |
| Mesmo fluxo, Windows/Compatibility | 77 | 156 | 21 falhas |
| Fluxo após correção, headless | 83 | 180 | PASS |
| Mesmo fluxo após correção, Windows/Compatibility | 83 | 180 | PASS |
| Adaptador isolado após correção, headless | 194 | 183 | PASS |
| Mesmo adaptador, Windows/Compatibility | 194 | 183 | PASS |

A contagem menor na falha ocorre porque a pescaria não começa e seus passos dependentes não são executados. Nenhuma dessas etapas omitidas é contabilizada como aprovação. Os dois fluxos corrigidos usam zero eventos de teclado auxiliar e liberam a cena/áudio sem recursos retidos. Os hashes antes/depois permanecem iguais durante cada rodada.

O analógico e a corrida funcionavam porque leem o estado global de `Input`. Esquiva, ferramenta, rede, vara e abertura dos menus dependem da entrega do evento a `_unhandled_input`. No Windows, o módulo emitiu 34 `InputEventAction`, mas nenhum chegou a `main._input`. O primeiro dash mostrou foco ativo, transformação estável, jogo iniciado e nenhum modal; não houve indício de um erro de coordenadas nesse caminho.

`tests/probe_touch_event_dispatch.gd` reproduz sem a cena principal ou qualquer mutação de Game:

| Caminho | headless | Windows gráfico |
|---|---|---|
| `Input.parse_input_event` fora de callback | estado + callbacks | estado + callbacks |
| `Input.parse_input_event` dentro de ScreenTouch | estado + callbacks | somente estado |
| `Input.action_press` + `Viewport.push_input` dentro de ScreenTouch | estado + callbacks | estado + callbacks |

Na [fonte oficial do backend Windows](https://github.com/godotengine/godot/blob/master/platform/windows/display_server_windows.cpp#L5119), `_dispatch_input_event` retorna quando `in_dispatch_input_event` já está ativo. O teste mínimo demonstra esse comportamento no binário local Godot 4.7.2 (`ed1daf0bf`). O link da branch oficial é uma referência explicativa, não uma afirmação de correspondência byte a byte com o executável instalado.

## Correção e regressão

`scripts/touch_controls.gd` mantém as mesmas InputActions, força analógica e fila de press/release. Atualiza o estado via `Input.action_press/release` e entrega uma vez pelo `Viewport.push_input`, sem reentrar no DisplayServer e sem chamar métodos de gameplay. Esse método percorre `_input`, GUI e `_unhandled_input`, conforme a [documentação oficial do Viewport](https://docs.godotengine.org/en/stable/classes/class_viewport.html#class-viewport-method-push-input). O toque original volta a ser marcado consumido depois do despacho; as guardas do mouse emulado permanecem.

A nova regressão pura verifica que um ScreenTouch real no pipeline de entrada produz exatamente uma pressão e uma soltura nos dois estágios de callback. Conferir só o sinal `action_emitted` ou `Input.is_action_pressed` teria deixado o defeito passar novamente.

O fluxo integrado conserva seus casos e critérios: título/prólogo, GUI nativa, analógico parcial, corrida, esquiva, contato agrícola e troca de tier, rede, recolhimento com nova pressão, pausa/mochila/diário, mouse residual e recuperação dos controles ocultos. Não foi substituído por chamadas de abertura de menus. A opção `--trace-input` acrescenta um observador que delega cada callback à produção exatamente uma vez e não consome eventos. No trace corrigido, dash chega a `_input` e `_unhandled_input` e inicia o timer em 0,24 s.

## Reprodução

```powershell
$touchGodot = (Get-Command Godot*console.exe | Select-Object -First 1).Source
& $touchGodot --headless --path . --script tests/probe_touch_event_dispatch.gd
& $touchGodot --path . --script tests/probe_touch_event_dispatch.gd --rendering-method gl_compatibility
& $touchGodot --headless --path . --script tests/test_touch_controls.gd
& $touchGodot --path . --script tests/test_touch_controls.gd --rendering-method gl_compatibility
& $touchGodot --headless --path . --script tests/test_touch_input_flow.gd -- --trace-input
& $touchGodot --path . --script tests/test_touch_input_flow.gd --rendering-method gl_compatibility -- --trace-input
```

As execuções usam save/preferências isolados e fixtures declaradas. No teste integrado, a emulação automática de mouse é desligada somente no harness; a sequência equivalente é injetada explicitamente para testar sua ordem. O observer é opcional. Não há afirmação de validação em hardware Android/iOS, navegador móvel, ergonomia ou notch físico. As capturas anteriores de layout continuam avaliações de geometria visual com fixtures; não substituem esta evidência funcional nem aprovam a arte legada.
