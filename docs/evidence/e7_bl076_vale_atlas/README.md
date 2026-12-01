# BL-076 · Mapa do vale em janela compacta

A ficha de cada destino tem sua própria rolagem. Os oito marcadores, o rodapé e o comando de retorno ficam na moldura. A ação de viagem fica fixa quando o destino visitado permite viajar. Em larguras que apertam a carta, a ficha passa para abaixo e acompanha o foco. [Reprodução original](../e7_comparativo_stardew/README.md#lunavale) · [Guia da intervenção](../e7_comparativo_stardew/guia-melhorias-lunavale.md#bl-076--mapa-que-cabe-na-janela)

| Verificação | Resultado |
| --- | --- |
| 960 × 540, oito destinos e controles de teclado | As fichas de Fazenda, Lunavale e as outras regiões ficam dentro da moldura enquanto o teclado navega e seleciona. |
| 640 × 360, texto ampliado, margens 42/22/38/22 px | A ficha cresce na rolagem. Verdelume, Bosque e Brejo continuam visíveis e alcançáveis, com áreas de toque distintas. |
| Redimensionar com o mapa aberto | O destino selecionado e o foco se mantêm. Em 520 × 360, a carta fica acima da ficha e a rolagem segue o foco do controle. |
| Controle e toque simulado | O direcional alcança e rola a ficha. O gesto de deslizar rola o texto. O retorno restaura o foco no botão Mapa da pausa. |
| Viajar para um destino visitado | O botão permanece fora da rolagem. A seleção volta ao mundo no destino solicitado. |

A campanha de distribuição passou em 16 verificações de geometria e nos fluxos de teclado, controle e toque pela fila de entrada da Godot 4.7.2. A rodada rodou sem janela no Windows e com renderização num Xvfb privado no WSL. Os testes usaram perfis temporários, controle e toque simulados. [Regressão da distribuição](../../../tests/test_e7_vale_atlas.gd) · [Regressão da E2](../../../tests/test_e2_vale_interface.gd)

- Lunavale selecionada em 960 × 540. A carta, a ficha e o rodapé ficam dentro da moldura. [Captura](01-lunavale-960.png)
- Lunavale selecionada em 640 × 360, com margens, fonte ampliada e indicação de toque. Todos os marcadores ficam inteiros. [Captura](02-lunavale-640-ampliado.png)
- Final da ficha compacta depois de rolar. Os destinos, o botão de voltar e o rodapé continuam disponíveis durante a leitura. [Captura](03-lunavale-640-rotas.png)

A carta do vale foi ajustada em `vertical_slice_map.gd` e `interface.gd`. O teste de regressão da E2 também percorre a planta da Aurora. [Carta do vale](../../../scripts/vertical_slice_map.gd) · [Moldura e retorno](../../../scripts/interface.gd)
