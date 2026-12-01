# Prado e cercas da Fazenda do Recomeço

O [quadro da queda no dia 9](../e7_comparativo_20_dias/lunavale/dia-09-02-copa_em_queda.png) expôs um padrão repetido mesmo longe das trilhas e barras separadas que pareciam soltas no terreno. A reprise parte da soleira, cruza o interior e volta até o mesmo tronco do sudoeste. O quadro da queda usa os três golpes normais de machado.

## O que mudou na distribuição

- A relva tem manchas baixas de cor e densidade, clareiras de trabalho em volta da casa e tufos de alturas diferentes no prado. A mesma paleta continua depois da borda visual do mapa. As trilhas ganham borda de terra e relva mescladas, com grãos de terra mais discretos no centro.
- As fileiras oeste e leste recebem duas travessas contínuas de madeira, junções com rebites, postes com sombras baixas e diferenças de altura e espaçamento. A base tem sete pixels de profundidade e fica na fileira de cultivo já protegida. As pontas permitem circular e os troncos conservam sua própria colisão.
- As quatro superfícies das estações são pré-assadas. A cena lê o recurso da estação em uso e reaproveita a textura e sua continuação ao voltar da casa. A grade, a geometria lógica das trilhas e as regras de cultivo continuam as mesmas.

## Comparação em 960 × 540

| Enquadramento | Antes | Depois |
| --- | --- | --- |
| Soleira e trilha em dia seco | [Imagem](antes/seco-casa.png) | [Imagem](depois/seco-casa.png) |
| Prado oeste em dia seco | [Imagem](antes/seco-oeste.png) | [Imagem](depois/seco-oeste.png) |
| Soleira com vento | [Imagem](antes/vento-casa.png) | [Imagem](depois/vento-casa.png) |
| Prado oeste com vento | [Imagem](antes/vento-oeste.png) | [Imagem](depois/vento-oeste.png) |
| Copa caindo com vento | [Imagem](antes/vento-queda.png) | [Imagem](depois/vento-queda.png) |
| Soleira com chuva | [Imagem](antes/chuva-casa.png) | [Imagem](depois/chuva-casa.png) |
| Prado oeste com chuva | [Imagem](antes/chuva-oeste.png) | [Imagem](depois/chuva-oeste.png) |

## Percurso e verificações

O [roteiro](../../../tests/test_e7_farm_meadow.gd) verifica o solo aberto e protegido, a entrada e volta pela casa, a aproximação de Lunavale, os dois lados e as pontas livres da cerca, a base do tronco e o espaço liberado depois da queda. O machado usa os cliques normais do jogo e deposita a recompensa no chão. Os dias avançam pelo calendário do perfil descartável e o roteiro verifica que o progresso é gravável. Cada versão repetiu 347 eventos de entrada em Xvfb privado.

Passaram as regressões [de circulação pelo pátio](../../../tests/test_e7_farm_courtyard.gd) com 33 verificações, [de cultivo](../../../tests/test_e7_farm_feedback.gd) com 35 e [de enquadramento e saída de mapa](../../../tests/test_e7_viewport_edges.gd) com 80. Os tempos de entrada e retorno incluem a instalação da região. O retorno também inclui os eventos e as esperas da soleira. [Registros anteriores](antes/roteiro.json) · [Registros da revisão](depois/roteiro.json)

## Pré-assadura e custo de entrada

O primeiro ensaio revelou o custo da pintura em jogo, com uma montagem de 171,7 ms sobre os 38,0 ms da arte anterior. O cálculo de pigmentos e tufos saiu do jogo. Em três execuções por versão alternadas em Godot headless, a mediana da primeira instalação foi de 70,8 ms na arte anterior, 184,8 ms com a pintura em jogo e 59,5 ms com a arte pré-assada. Reentradas nos recursos pré-assados levaram 1,9 a 3,1 ms. As medidas observam esta máquina. [Amostras do terreno](medicao-terreno.json)

Os quatro recursos lossless ocupam juntos 428.864 bytes. Chão e bordas somam 8.404.992 bytes de pixels lógicos na estação ativa, com o mesmo tamanho da composição anterior. O percurso primavera, verão, outono, inverno e primavera liberou a textura anterior a cada troca e reutilizou a textura da estação vigente em cada retorno imediato. Cultivos, árvores, clima e progresso são aplicados pelo jogo sobre a superfície.

A comparação SHA-256 dos oito rasters provou igualdade de pixels com a pintura em jogo. Os sete quadros completos da reprise em Xvfb, incluindo a queda, também coincidiram byte a byte. Um PCK de teste foi montado em um projeto separado, onde os quatro recursos foram carregados em 14,1 a 20,2 ms e repetiram os mesmos hashes. [Equivalência dos quadros](equivalencia-pre-assada.json) · [Verificador de recursos e PCK](../../../tests/test_e7_farm_raster.gd)

O [gerador de arte](../../../tools/bake_farm_meadow.gd) lê a geometria do mapa e regrava os quatro recursos com `godot --headless --path . --script res://tools/bake_farm_meadow.gd`. Novas mudanças na planta da fazenda devem gerar novos recursos antes da integração. A instalação compara a máscara de trilhas gravada com a geometria do mapa.
