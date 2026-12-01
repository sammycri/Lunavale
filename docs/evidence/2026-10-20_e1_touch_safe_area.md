# BL-013.01 — área segura na apresentação por viewport

A mudança para `viewport` com escala inteira revelou um erro real no getter usado pelo HUD: com popups embutidos, `CanvasItem.get_screen_transform()` não continha a escala final, as barras nem a origem da janela. A fórmula pura de inversão do retângulo estava correta; o transform fornecido a ela estava no espaço errado. A correção ficou exclusivamente em `scripts/touch_controls.gd` e foi verificada no backend gráfico, além dos testes headless.

O [registro durável](2026-10-20_e1_touch_safe_area.json) preserva os getters efetivamente lidos, retângulos sintéticos, hashes e resultados. O probe reproduzível é `tests/probe_safe_area_viewport.gd`; relatórios e logs completos ficam em `test-results/`.

## Diagnóstico e contrato

Na [implementação oficial de CanvasItem](https://github.com/godotengine/godot/blob/master/scene/main/canvas_item.cpp), `get_screen_transform` compõe o popup base com a transformação global do canvas. Na [implementação de Window](https://github.com/godotengine/godot/blob/master/scene/main/window.cpp), o popup base retorna identidade quando subwindows estão embutidas. A transformação final da janela contém a apresentação do viewport. Isso explica a diferença observada com `gui_embed_subwindows` ligado e desligado. Essas fontes explicam o comportamento; a prova executável usa o binário local Godot 4.7.2, hash `ed1daf0bf001b61586d9930840f2f1394092c079`.

O novo `local_to_display_transform()` compõe, nesta ordem, origem nativa da janela, `Window.get_final_transform()` e `get_global_transform_with_canvas()` do HUD. O canvas é o da camada de interface, sem câmera do mundo. A origem entra uma vez. `safe_insets_for_rect` aplica a inversa e recorta no retângulo lógico. `refresh_safe_area` continua preservando o override explícito de fixtures.

Android e iOS usam origem zero explicitamente, sem chamar a API de posicionamento desktop. A [implementação Android](https://github.com/godotengine/godot/blob/master/platform/android/display_server_android.cpp) retorna `Point2i()` em `window_get_position`. O [backend compartilhado herdado pelo iOS](https://github.com/godotengine/godot/blob/master/drivers/apple_embedded/display_server_apple_embedded.mm) também retorna zero e declara janela fullscreen; sua área segura deriva dos insets UIKit convertidos em pixels. Não foi necessário introduzir uma chamada que apenas emitisse “not implemented”.

O getter aceita somente o HUD de uma Window nativa. Fora da árvore, em SubViewport ou em Window embutida, retorna `null`: não inventa composição de ascendentes. A leitura automática mobile falha de forma explícita fechando a área útil do overlay nesse contexto não suportado; fixtures com insets explícitos continuam possíveis. Não houve alteração de texto ou conteúdo técnico na interface do jogador.

## Prova gráfica independente

O probe criou uma janela nativa sem borda em `(19,31)`, com HUD lógico `960×540`. Comparou os getters reais com a apresentação esperada calculada a partir do tamanho nativo observado e da escala inteira configurada. Não passou uma transformação manual ao getter de produção.

| Janela nativa | Apresentação esperada | Insets pelo getter antigo, popups embutidos | Insets pelo getter corrigido |
|---|---|---|---|
| 960×540 | 1×, sem barras | 59/55/9/0 | 40/24/28/20 |
| 1440×810 | 1×, barras 240/135 | 299/190/0/0 | 40/24/28/20 |
| 1920×1080 | 2×, sem barras | 99/79/0/0 | 40/24/28/20 |
| 2400×1080 | 2×, barras laterais 240 | 339/79/0/0 | 40/24/28/20 |

Foram 16 combinações de janela, popups embutidos ligados/desligados e offset local `(0,0)`/`(7,11)`, sem falhas. Doze casos adicionais de recorte lateral verificaram tanto invasão real de 60 pixels lógicos como recorte de 100 pixels inteiramente dentro da barra. Em 1440 e 2400, este último produz zero insets. O offset local foi aplicado exatamente uma vez. Os hashes do probe, módulo e projeto permaneceram iguais antes/depois.

Os retângulos de área segura são fixtures em coordenadas globais, não leituras de notch físico. O tamanho nativo, posição, getters e backend são reais: Windows, Compatibility/OpenGL, RTX 3060 Ti. A validação em aparelhos Android/iOS continua pendente; a verificação do ramo de origem móvel nesta rodada é por fonte oficial e revisão de código.

## Regressão afetada

| Suíte após o ramo mobile final | Headless | Windows gráfico |
|---|---:|---:|
| Adaptador de toque | 197 verificações / 183 eventos / zero falhas | 197 / 183 / zero falhas |
| Fluxo real integrado | 83 verificações / 180 eventos / zero falhas | 83 / 180 / zero falhas |

O fluxo integrado foi executado sem observador e com zero eventos auxiliares de teclado. Conserva os mesmos casos de título/GUI, analógico parcial, corrida, esquiva, contato agrícola, rede, nova pressão de recolhimento, menus, mouse residual e recuperação do perfil oculto. Saves/preferências são isolados; áudio e cena foram liberados. Os hashes antes/depois do fluxo permaneceram estáveis. Os três novos checks puros cobrem o getter da Window nativa e a rejeição explícita de nó fora da árvore/SubViewport.

```powershell
$touchGodot = (Get-Command Godot*console.exe | Select-Object -First 1).Source
& $touchGodot --headless --path . --script tests/test_touch_controls.gd
& $touchGodot --path . --script tests/test_touch_controls.gd --rendering-method gl_compatibility
& $touchGodot --headless --path . --script tests/test_touch_input_flow.gd
& $touchGodot --path . --script tests/test_touch_input_flow.gd --rendering-method gl_compatibility
& $touchGodot --path . --script tests/probe_safe_area_viewport.gd --rendering-method gl_compatibility
```

Esta prova corrige a conversão geométrica e confirma regressões funcionais; não aprova arte legada, ergonomia móvel nem simula a homologação em hardware. A divergência anterior de despacho de eventos permanece documentada separadamente em `2026-10-20_e1_touch_dispatch.md`.
