# Ponto lógico e ponta desenhada da picareta: parecer restrito

30/10/2026. **Q25 é uma escolha de apresentação de Lunavale; os extratos existentes não o demonstram como reprodução do Stardew. Também não certificam uma distância numérica entre os pés visíveis e a ponta metálica no instante de mineração.** Consulta estática a textos já extraídos, sem nova engenharia reversa, leitura de assembly/asset original, engine, imagem ou janela. Nenhum código ou sprite proprietário foi copiado.

## O que escolhe a célula na referência

Na leitura existente da versão 1.6.15.24356, `StandingPixel` é o centro inteiro da caixa de colisão, não uma marca medida na bota. Sem montaria, a caixa tem 48×32 unidades. A célula do ator deriva desse ponto dividido por 64. A posição vertical da caixa ainda depende de `Sprite.getHeight`; não substituí essa dependência por uma altura presumida.

O fallback direcional de `GetToolLocation` fica 48 unidades além da borda correspondente da caixa. Portanto, medido **a partir do centro da caixa**, o ponto fica a 64 unidades em N/S e 72 em E/W. O ramo especial para clique na própria célula quando a ferramenta não a aceita usa 64 além da borda: 80 e 88, respectivamente. São pontos condicionais do algoritmo, não um alcance radial universal. Há ainda seleção por clique próximo e tentativas transversais de ±8 quando não há objeto na primeira consulta.

`useTool` consulta esse ponto e encaminha coordenadas inteiras a `Pickaxe.DoFunction`, que as divide por 64 para consultar a célula/objeto. Nos mapas não negativos usuais isso resolve o tile; não alego equivalência a floor para coordenadas negativas. O recorte não usa pixels da ponta como autorização do dano e tampouco comprova snapshot imutável no início em todos os caminhos de entrada.

## O que o desenho realmente demonstra

`drawTool` usa ferramenta separada, retângulo, origem, rotação, escala 4 e offsets por etapa. Sua base parte da posição local do ator, com armOffset/jitter, e o deslocamento vertical incorpora salto. Essa base não é `StandingPixel` nem uma ponta ou palma medida. As rotações no terceiro quadro são +45° em E, −45° em W e 0° nas vistas verticais, com recortes/origens próprios. Isso comprova uma construção visual separada, não o comprimento chão→ponta.

A sequência nominal tem cinco poses/475 ms; a chamada de efeito inicia a terceira, a 140 ms em N/E/W e 190 ms em S, sob os modificadores documentados. Isso não é medição de vídeo nem garante duração renderizada. Ao norte a própria ordenação pode ocultar a ferramenta.

Não existe neste conjunto consultado uma medição composta que registre simultaneamente pés visíveis, projeção metálica, borda ativa, transforms e oclusão no marco. As pranchas antigas de corpo explicitamente não recompõem roupa/cabelo/ferramenta/cenário. **Assim, pés→ponta visível permanece não determinado neste parecer.** Não igualar GetToolLocation à ponta nem converter um offset de desenho em distância dos pés. As fontes contêm quatro direções; não provam quatro diagonais.

## Comparação com Lunavale

| Grandeza | Referência comprovada | Lunavale atual |
| --- | --- | --- |
| Tile | 64 unidades; fonte mínima 16, zoom 4 | 32 unidades |
| Ponto lógico direcional padrão, relativo ao centro da bbox | N/S 1 tile; E/W 1,125 tile | Seleção da célula vizinha por heading/ponteiro, independente de Q |
| Ponto de apresentação | Não medido como pés→ponta | Q = origem contínua + heading × 25; 0,78125 tile |
| Diagonais | Sem piloto visual comprovado nesta leitura | Heading normalizado; componentes Q25 ≈17,678 |

A redução puramente dimensional 64→32 faria os pontos lógicos padrão acima virarem 32/36, **não 25**. Essa conta não prescreve alcance, arte ou novo Q. `WorkIntent` declara REACH25 como apresentação; a célula vem de `WorldGrid`. `ResourceGeometry` declara a elevação12 como escolha manual. O renderer calcula a aresta a partir de ferramenta/palmas/rotação e contato a partir da pose: alterar Q isoladamente não reposiciona a família publicada.

Conclusão para o plano artístico: não há fundamento nesta referência para tratar todos os gaps atuais como erro de um único número a substituir. O contrato lógico escolhido e a autoria/contato visual precisam continuar separados. Este parecer não altera nem aprova R3, neighbor8 global, poses, tiers, publicação ou E1. As medidas de gaps comunicadas pela coordenação não foram recalculadas aqui.

Recibo: `review01.json`, com hashes dos arquivos efetivamente consultados e limites explícitos. Os extratos proprietários permanecem privados; o recibo contém somente caminhos e hashes.
