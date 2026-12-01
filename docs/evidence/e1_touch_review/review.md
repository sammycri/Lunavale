# BL-013.01 — revisão visual do HUD de toque

Captura final em **20/10/2026, 20:06:33 UTC**, Godot 4.7.2, Windows, OpenGL Compatibility, NVIDIA GeForce RTX 3060 Ti. A janela nativa, o viewport lógico e as cinco imagens têm **960×540**. Não houve exportação do jogo.

## Escopo e identificação das figuras

O roteiro `tests/render_e1_touch_review.gd` instancia a cena principal real, com controles de toque reais e preferência `on`. Cada figura é uma **fixture declarada**, com novo estado em memória, posição no Bosque `(800,544)` e save/preferências em diretório `user://` exclusivo do processo. Os menus são preparados por `main.show_inventory()` e `main.show_options()`, e o popup por `OptionButton.show_popup()`. Não há injeção de teclado, mouse ou toque nesta captura final; ela valida composição visual, não o percurso de entrada. O save pessoal não foi acessado.

Os rótulos ficam nesta tabela e no manifest, sem desenhar uma faixa artificial sobre o HUD.

| Figura | Fixture | Inspeção a1× |
| --- | --- | --- |
| `fixture_forest_normal.png` | Toque visível; margens zero | Legendas dentro dos botões, missão e cabeçalhos livres, barra de ferramentas separada dos controles. |
| `fixture_forest_safe.png` | Margens lógicas esquerda40/topo24/direita28/base20 | HUD e controles acompanham a área segura `(40,24,892,496)`, sem recorte nem sobreposição com missão, cabeçalhos ou barra. |
| `fixture_inventory_safe.png` | Mochila real, mesmas margens | Painel `(52,36,868,472)` dentro da área segura; fechamento, abas, lista, item, ação e rodapé visíveis. Texto longo usa a rolagem existente. Controles de gameplay ocultos durante o modal. |
| `fixture_settings_safe.png` | Opções reais, mesmas margens | Painel `(116,41,740,462)` dentro da área segura; seletor e Voltar visíveis; cartão de movimento e rodapé descrevem toque. |
| `fixture_settings_selector_safe.png` | Popup real aberto | Automático, Sempre visíveis e Ocultos aparecem inteiros dentro da tela; nenhuma opção cortada. |

## Achados resolvidos nesta revisão

- **Interagir:** o rótulo cruzava o círculo de 64 px. O alvo passou a 72 px, com o retângulo de hit correspondente; ajuste de fonte por largura protege áreas seguras menores. As imagens finais mostram o texto contido e separação de Usar/Esquiva.
- **Dicas de dispositivo:** o HUD mostrava WASD/Shift/Ctrl no perfil touch. A imagem final usa Analógico, Correr, Usar e Interagir.
- **Menus:** o inventário sobrescrevia o rodapé de toque com instruções de teclado e as opções mostravam apenas WASD/Shift/Ctrl. A recaptura final confirmou os textos de toque nos dois locais.
- **Retorno com controles ocultos:** foi acrescentado um botão Pausa normal ao HUD desse perfil. A comprovação de funcionamento é o teste integrado abaixo; estas cinco figuras usam o perfil `on` e não são uma captura do botão de fallback.

## Evidência funcional separada

Após o aumento de Interagir, `test_touch_controls.gd` passou **190 verificações / 181 eventos**, incluindo ausência de interseção com Usar/Esquiva nos tamanhos suportados. `test_touch_input_flow.gd` passou **83 verificações / 180 eventos / zero teclado**, com fontes estáveis e liberação completa da cena. O caso `hidden_touch_recovery` abre Pausa→Opções e volta ao jogo por ScreenTouch puro. As mudanças `off/on` são fixtures explícitas aplicadas à preferência isolada; esse caso não afirma selecionar a opção pelo popup. A interação do seletor pertence ao teste de interface.

Esses resultados precedem o último ajuste exclusivamente textual do rodapé/cartão. A captura final possui seus próprios hashes, e o root confirmou **152 verificações de interface aprovadas** após esse ajuste textual. Não se repetiram mineração, combate ou campanha para mudanças de texto.

## Tentativas preservadas e limites

- `test-results/e1_touch_review_attempt1`: roteiro inválido, com pedido de botão inexistente “Fechar” (o botão real é `×`) e ação incidental durante a injeção gráfica. O processo foi interrompido; não é PASS.
- `test-results/e1_touch_review_attempt2`: a injeção sintética de ScreenTouch no roteiro GPU não abriu os menus, apesar de o fluxo headless passar. Manifest registra cinco falhas e fontes estáveis. A causa específica do desvio desse roteiro gráfico não foi estabelecida; não é aprovação de entrada nem prova de defeito em hardware móvel.
- `test-results/e1_touch_review_before_text_fix`: primeira composição válida por fixtures, preservando os textos inadequados encontrados. Substituída pelas cinco figuras finais.

As figuras finais foram inspecionadas individualmente. O manifest registra SHA-256 de cada PNG e das dez fontes antes/depois; todas as fontes ficaram estáveis e os cinco hashes de imagens foram reconferidos. A execução terminou sem falhas ou avisos e sem recursos de áudio/cena retidos. O renderer foi encerrado e a GPU liberada para a outra revisão.

**Limites:** inspeção técnica de layout em tela de desktop, com margens simuladas. Não certifica ergonomia, notch, navegador, Android/iOS físicos ou controles físicos. Não aprova a arte antiga do cenário/NPCs que aparece ao fundo e não libera, isoladamente, os gates de direção de arte/animação.

## Reprodução e referência da área segura

Executar com Godot console, a partir da raiz do projeto:

```powershell
& $godot --path . --script tests/render_e1_touch_review.gd --rendering-method gl_compatibility
```

A conversão de área segura usa a inversa de `CanvasItem.get_screen_transform()` e interseção com o retângulo lógico. Assim, uma margem ocupada apenas por letterbox não reaparece sobre o conteúdo. O helper puro cobre 2400×1080, 2640×1080, deslocamento global da janela e margens que realmente invadem a imagem. Base documental: [transformação global de tela](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html#class-canvasitem-method-get-screen-transform) e [área segura de exibição](https://docs.godotengine.org/en/stable/classes/class_displayserver.html#class-displayserver-method-get-display-safe-area). Esses testes geométricos não substituem medição em dispositivo físico.
