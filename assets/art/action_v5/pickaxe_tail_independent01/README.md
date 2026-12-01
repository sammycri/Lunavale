# Cauda curta — parecer independente estático

21/10/2026. **Favorável às quatro fontes revisadas no recorte de pixels, acabamento e proporção estática.** A coordenação liberou a entrega fechada antes desta avaliação. Não pintei, consultei serviço gerativo, executei Godot/import/GPU ou substituí fonte normal. Este parecer não aprova corpo, rig, trajetória, contato, ciclo, integração ou publicação.

Vi as ferramentas antes/depois em1×/4× e o **mesmo G0** nas composições nativa e CPU47, também em1×/4×. Na E, a sobra longa que saía atrás da mão foi removida; o cabo agora termina perto da palma, sem parecer amputar o trecho de pega ou transformar a picareta em outro objeto. O pequeno término escuro/chanfrado é legível, ligado à madeira, e não um pixel flutuante. O cabeçote mantém forma e massa. Nas três N, o término acompanha a direção de cada haste em escorço, sem degrau isolado, alargamento ou franja transparente aparente. O detalhe4× não revelou acabamento que bloqueie o aceite estático, e a família continua reconhecível em1×.

No G0 comparado, a mudança visível é a extensão atrás da primária. Cabeça, roupa, braços, cuff e pegadas permanecem os mesmos. O after não foi favorecido por deslocar ator, girar ferramenta, mudar anchor ou promover a ferramenta inteira para frente do corpo. A cauda pode ficar parcialmente oculta pela mão/corpo nessa ordem; não é necessário torná-la longa para aparecer. As composições são CPU diagnósticas, **não Main ou equivalência de seu raster**. Não se acrescenta aqui um novo aceite da anatomia G0 ou de sua cadeia numérica, ainda retida.

## Conferência própria de pixels

`observe.py`, executado uma única vez depois da liberação explícita, leu os PNGs originais novos e as quatro máscaras aprovadas. `readback.json` preserva os resultados independentes:

- Canvases40×56/40×48/40×44/40×40 mantidos; alpha binário, sem novo alpha ou cor opaca fora das sete cores originais.
- **169 remoções obrigatórias** em RGBA(0,0,0,0),4 remoções de cantos dentro das tampas e11 recolorações:184 diferenças. Outros11 pontos de tampa autorizados ficaram literais. **7.325 RGBA protegidos exatos**, inclusive transparência, sem qualquer diferença fora das duas máscaras.
- P/S/aresta e vizinhanças3×3 literais; todo o semiplano de trabalho do lado P→metal permanece RGBA exato. Comprimento/vetor P→aresta e autoridades de anchors não foram alterados.
- Término opaco conectado à primária, com material real na faixa4..5 do próprio eixo. A decisão `t≤5` usa comparação inteira exata `dot²≤25·|P−S|²`, sem epsilon ou confusão entre distância longitudinal/radial. Mede-se o centro nativo declarado, não o canto externo do quadrado de pixel.

| Fonte | Máximo longitudinal novo após P |
|---|---:|
| E |5.000000000 |
| N longa |4.807619738 |
| N média |4.919349550 |
| N curta |5.000000000 |

A conexão foi verificada em8-adj e os componentes4/8 foram registrados. Não tratei conectividade4 de todo o aço como requisito de arte: a fonte E mantém sua aresta diagonal protegida, e a tampa pertence ao componente da primária. Os números corroboram o acabamento observado, não substituem o julgamento de proporção.

## Mesma referência G0 e entrega para curadoria

`fixed_transform_and_sockets.json` coincide com o fixture G0 literal: origem nativa(28.765583038330078,38.648582458496094),75°, P de pele29,39/S36,37, pivô32,60, registro0,0 e47/56. As três camadas copiadas têm os mesmos bytes/rects/depths e o equipamento é idêntico, exceto o caminho da textura. O código do comparador aplica os mesmos parâmetros aos dois lados; somente a PNG da ferramenta varia.

**Autoridade E atual: toolP(14,32), toolS(14,24), edge(24,9), pelo fixture G0.** A estática histórica com P14,40 é legado e não serve de autoridade para curar estes arquivos. As N conservam seus contratos próprios. `curation_handoff.json` dá caminhos/SHA/canvas/anchors exatos dos quatro PNGs novos para uma cópia futura byte a byte, sem depender de apelidos antigos.

Os17 arquivos do plano continuam exatos, índice SHA`811e032f951eaf03047b78b1b7484b82d54fe76070b81cd7cfdb7d537e23eb05`. Os85 da revisão continuam exatos, SHA`b6c6731f6b775b6d473077d5ab440e4def71b7933e6528786e754d55a63bcfca`. Quatro originais anteriores e autoridades também permanecem literais; não se reescrevem seus índices/história. `project.godot` mantém seus bytes locais conhecidos. Este relatório é uma pasta irmã posterior, com índice próprio compacto.

Limite do aceite: fontes estáticas e a correção de proporção solicitada por Sammy. Futuros imports, holds Main, ordem real com minério, releitura de rig/cobertura de frações/extração e substituição de catálogo são gates próprios. O plano S antigo continua suspenso e precisa respeitar a nova decisão de sobra curta antes de qualquer autoria; não foi retomado por esta revisão. Custos da revisão independente:0 chamadas remotas/0 incluídas/US$0.
