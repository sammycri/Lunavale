# Revisão visual do indicador na aproximação natural

21/10/2026 — parecer da frente de arte, por inspeção dos três PNGs originais em `view_image`,960×540/1×. **Favorável, restritamente, à identificação da célula nas três capturas. A qualidade da camada norte permanece retida para revisão visual.** E/SE têm leitura clara; N conserva localização reconhecível, mas desenha o contorno sobre o herói.

Os PNGs estão em `test_mining_natural_approach_renderer10/stills/`:

| Captura | SHA256 |
| --- | --- |
| `central_stone_60_f0_d0.png` | `1aba3f164dc037795a0f025147765edba8a038e56383d988039d44a688985348` |
| `central_stone_60_f0_d1.png` | `a49661478a828889466b65c61ecc01c27a75bc88623f2997f6fe74e3fc2170d8` |
| `central_stone_60_f0_d6.png` | `d38c0ea89320dd916861d3697061d5c3cbb0a5fb65173a1f09472ea39b5ebff2` |

## Correspondência com o roteiro

O teste declara pedra1×1 em `ORE_CELL=(25,21)`, grade32, quatro materiais reais e caminhos centrais sem offset lateral. Estas três imagens são somente pedra/60Hz/fração subpixel0,25, **antes de Space**. Os spawns abaixo são calculados da receita; não são posições de contato medidas no bitmap.

| Entrada | Spawn declarado | Leitura na captura |
| --- | --- | --- |
| d0/E | `(752.25,688.25)` | Pedra e quadrado à direita dos pés. Contorno fino e preenchimento distinguem uma célula, com espaço visível entre ator e borda. |
| d1/SE | `(752.25,624.25)` | Quadrado abaixo/à direita dos pés, coerente com a aproximação diagonal. A pedra fica na parte superior da célula; o indicador demarca chão, sem se limitar à silhueta do minério. |
| d6/N | `(816.25,752.25)` | Quadrado acima dos pés; botas ficam abaixo da borda inferior. O corpo alto se sobrepõe visualmente à célula, enquanto a pedra fica parcialmente encoberta. |

A localização relativa coincide com as direções esperadas e com o mesmo alvo lógico do roteiro. Não medi coordenadas mundiais dos pés pela imagem nem usei isso como comprovação de colisão/seleção. O JSON final deve fornecer essas posições, intenção, custo e resultado.

## Ressalva específica de N

Consigo reconhecer o quadrado inteiro como tile imediatamente ao norte pelos seus lados/borda inferior e pela posição dos pés. Entretanto, o traço atravessa cabelo/rosto e tronco e pode parecer uma moldura do personagem em leitura rápida. É um problema de apresentação/ordem da camada; não é justificativa para aprovar essa composição como acabamento. Deve continuar explícito no gate visual de BL-011.04, conforme coordenação, sem esconder a ressalva sob o resultado numérico futuro.

O contraste foi suficiente neste chão aberto. Não se comprovou leitura sobre pisos densos, reflexos, combate, múltiplos minérios ou outra paleta. Apesar dos arrays de cenário removidos, permanecem terreno, placa regional, Rui/outros NPCs e HUD de Main; não é um mapa de produção vazio ou uma composição artística homologada.

## Limites

Parecer estático e anterior ao golpe: não aprova mineração funcional, animação, peso, pegadas, arte mineral/cenário, retorno ou o conjunto das oito direções. Renderer10 ainda executava388 casos e Full10 rodava separadamente durante esta leitura; **nenhum PASS funcional foi antecipado**. Não houve motor, edição de imagens/código ou alteração das fontes pelo revisor.

Atualização da coordenação: NaturalRenderer14 repetiu8.941 checks/388 casos/0 falhas na fonte final. Seus três PNGs são byte-idênticos aos desta revisão; hashes no renderer14_gate.json. Full14 passou58 suítes+import/353 fontes estáveis e a revisão final aceitou a leitura funcional. O contornoN permanece retido em BL-011.04.
