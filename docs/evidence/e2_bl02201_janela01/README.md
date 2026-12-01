# BL-022.01 — Janela, tela cheia e seleção de tamanho

Em 22/11/2026, o Godot 4.7.2 em modo Compatibility reproduziu a captura do playtest. Com escala inteira, a janela maximizada de 1920×1009 projetava 960×540 em (480, 235). A escala fracionária com expansão do viewport preencheu o cliente mantendo a proporção do mundo e a filtragem existente dos sprites. Na escala fracionária, a largura de cada pixel de origem na tela pode variar em um pixel físico. [Captura do playtest](../e2_bl022_revisao01/10_playtest_janela_maximizada.png) · [Configuração do projeto](../../../project.godot) · [Godot, múltiplas resoluções](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html)

| Caso | Cliente físico | Área projetada |
| --- | ---: | ---: |
| Controle anterior maximizado | 1920×1009 | 960×540 |
| Maximizado corrigido | 1920×1009 | 1920×1009 |
| Janela 16:9 | 1280×720 | 1280×720 |
| Janela 16:10 | 1280×800 | 1280×800 |
| Janela 21:9 | 1680×720 | 1680×720 |
| Janela reduzida | 800×450 | 800×450 |
| Tela cheia | 1920×1080 | 1920×1080 |

O teste abriu **Opções** por clique após cada redimensionamento, voltou com Esc, conferiu a mira no mundo maximizado e abriu o menu por toque em paisagem com margens seguras simuladas. Também escolheu 800×450, alternou tela cheia e janela, recarregou a preferência do disco e retornou ao tamanho padrão com **Automático**. Arquivos de preferências anteriores continuam carregando com tamanho automático. Um segundo teste percorreu a história da fazenda à Aurora com eventos de toque e margens simuladas. [Teste de janela](../../../tests/test_e2_display_layout.gd) · [Teste integrado por toque](../../../tests/test_e2_touch_story.gd)

Em desktop, o seletor oferece tamanhos que cabem na área útil do monitor. Tela cheia preenche o monitor com a configuração atual do sistema. Web e dispositivos móveis usam a área concedida pelo sistema ou navegador. Os testes foram feitos no Windows, com toque simulado. Navegadores e aparelhos físicos seguem na validação de plataforma.

As imagens mostram a textura lógica retornada pelo Godot. As medidas acima registram sua projeção na janela física. [Fazenda maximizada](01_fazenda_maximizada.png) · [Opções em janela de 800×450](02_opcoes_800x450.png)
