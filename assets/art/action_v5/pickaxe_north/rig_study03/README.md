# Estudo alternativo N03 — encerrado, não adotado

21/10/2026. Exploração exclusivamente em CPU solicitada pela coordenação. **Não altera nem substitui N02.** Não houve desenho, captura, novo bitmap, perfil executável, contato/solver ou mudança em arquivos normais.

A suspeita de que r8 não alcançaria a aproximação natural não se confirmou no teste de caminhada. A coordenação comunicou794 verificações/144 gestos, quatro perfis, três faixas de aproximação e30/60/144Hz sem achados. Esse resultado pertence à frente QA; não foi produzido por este estudo. Por essa evidência, a coordenação encerrou a exploração e manteve N02 para o primeiro contato corporal mínimo. Nenhum alcance mínimo novo foi escolhido.

## Hipótese examinada

A trajetória ativa estudada vai de r25/8° a r16,5/−90° e termina em r4, r5 ou r8/−180°. A ponta fica em `(0,-r-12)`. São parâmetros de sensibilidade, sem consultar alvo/minério. O tronco hipotético desloca os ombros de0 para+5 e volta a0 pixels lógicos X; uma única continuação comum autorizada usa+5,5 no meio. O controle mantém0. Todas as curvas são lineares entre os mesmos três nós; o canto de velocidade no nó central não foi suavizado nem aprovado como movimento.

Pés, pivô `(32,60)`, registro N `(0,2)`, densidade47/56, ferramenta original e comprimentos separados dos dois braços foram preservados. A rotação leva as mãos para cima da aresta próxima: em r4/−180°, a primária fica em `(31,27,936)` e a secundária em `(28,31,936)` nativos do corpo; em r5, ficam em `(31,26,745)` e `(28,30,745)`. Os números incluem o registro original. Isso é geometria 2D de anchors, não anatomia ou palma pintada.

## Resultados por comprimento

Cada caso foi amostrado10.001 vezes. A tabela mostra a menor folga esquerda/direita até a extensão máxima da respectiva cadeia, em pixels nativos. Uma folga negativa é falha real, sem tolerância adicionada.

| Mínimo hipotético | Tronco0→5→0: E / D | Tronco0→5,5→0: E / D |
| --- | --- | --- |
| r4 | +0,10051 / +2,37302 | +0,50166 / +2,04418 |
| r5 | **−0,03022** / +2,37302 | +0,35419 / +2,04418 |
| r8 | **−0,55678** / +2,17047 | **−0,23209** / +1,92285 |

Sem inclinação, a esquerda falha em todos os três casos, com déficit máximo entre4,7317 e4,7683 nativos. O caso r5/+5 falha no intervalo de progresso0,5851..0,6326; a continuação+5,5 remove essa falha por comprimento, mas a folga0,35419 é menor que0,5 e fica **restrita**, conforme o critério da coordenação. r8/+5,5 continua impossível no trecho0,5950..0,7301.

Mesmo r4/+5,5 não demonstra folga robusta de0,5: o mínimo amostrado0,50166 fica apenas0,00166 acima desse valor. Um limite conservador pela velocidade dos parâmetros e espaçamento da amostra dá piso contínuo0,49778. Não se deve tratar a malha numérica como prova exata do limiar. O cálculo desse limite está no script/JSON e não relaxa comprimentos.

Os dois ramos de cotovelo de sinal fixo foram acompanhados separadamente, sem alternar ramo para encaixar o punho. r4/r5 com+5,5 não apresentam lacuna de alcançabilidade; o maior passo entre amostras adjacentes é0,00561 nativo para espaçamento de progresso0,0001. Os casos com trecho inalcançável não recebem uma continuidade inventada através da lacuna. Continuidade de círculos e comprimento não aprovam orientação anatômica, contato com tronco ou punhos.

A primária passa para a direita da secundária na projeção em progresso≈0,22893. A separação rígida5 nativa continua intacta, mas os planos dos braços e a torção/ordem das mãos precisariam de autoria. Isso não permite trocar mão ou grip silenciosamente.

## Cobertura alpha: risco, não render

`alpha_baseline.json` projeta os87 centros de pixels de aço contra o idle N original opaco, sem fabricar uma máscara de tronco inclinado. Foram1.001 amostras por mínimo hipotético. Todos os centros ficam cobertos pela referência em trechos temporários:

| Hipótese | Progresso com todos os centros cobertos |
| --- | --- |
| r4 | 0,587..0,648 e0,653..0,657 |
| r5 | 0,593..0,633 e0,640..0,648 |
| r8 | 0,613..0,619 |

Essas contagens são de centros nativos projetados, **não pixels lógicos rasterizados, altura3D ou legibilidade humana**. A pose inclinada real poderia revelar ou encobrir outra área. O estudo não elimina a oclusão correta nem comprova que a virada de180° lê um golpe N; também não autoriza desenhar ferramenta inteira à frente do corpo.

## Encerramento

Quatro entradas foram medidas antes/depois sem alteração. `analysis.json` preserva todos os casos, falhas, margens e ramos; `alpha_baseline.json` conserva a cobertura. Não houve custo, GPU ou nova arte. Os fontes N02 e seu filme/índice permanecem congelados; este diretório tem um índice próprio e não muda o handoff anterior.

**Não adotar este estudo, não prosseguir para+6,5 ou outro ângulo.** A frente está disponível para uma pose corporal N mínima gratuita, aguardando autorização e a fase representativa escolhida pela coordenação com os tempos reais de QA. A fonte da ferramenta permanece a original; N02 continua sendo a hipótese de guia em uso.
