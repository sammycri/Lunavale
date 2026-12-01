# G0 — uma nova candidata estática

Autoria autorizada somente para G0 pelo Workbench gratuito. O core é C1 literal, o braço distante é G1 literal e o próximo foi redesenhado dentro da máscara exata103. Nenhum arquivo de C1/G1, socket aceito, perfil, alcance, relógio, runtime ou catálogo foi alterado.

## Desenho e palmas reais

A nova cadeia próxima mantém a manga perto de(29,33), fecha o cotovelo em torno de(26,37..38), segue pelo antebraço/cuff creme e termina na palma **P(29,39)**. O contorno de dedos/polegar e a manga foram desenhados por fileiras próprias; nenhum membro ou bloco de mão de G1 foi traduzido ou escalado. A cadeia tem67 pixels opacos conectados por4-adj; todos estão nas103 coordenadas autorizadas, sem expansão. O pixel P tem RGBA(250,200,145,255), em uma vizinhança de10 pixels de pele conectada.

O braço distante mantém **os58 pixels completos de G1 nas mesmas coordenadas e RGBA**, incluindo a restauração local de tecido. Seu subconjunto frontal de30 pixels também é literal. A secundária **S(36,37)** continua no mesmo pixel de pele de G1, RGBA(250,200,145,255), em uma região local de13 pixels de pele conectada. As cadeias opacas resultam em dois componentes,67 e58, sem ilha/membro adicional.

P29,39 também coincide com uma cor de pele existente em G1. Isso não foi tratado como autorização para mudar o socket de G1: a G0 tem outra manga/antebraço/contorno completo, e o socket aceito de G1 permanece28,40. A igualdade de uma cor isolada não certifica anatomia; a candidata deve ser julgada pelas camadas e comparação.

`body_base_reference.png` preserva os bytes de C1/body_base.png, SHAec3def4dc014795c59225772c013a1432dee60fea9a283f741a021b73633de2a. Cabeça/mandíbula y0..30 e corpo inferior y45..63 coincidem literalmente. O composto altera117 pixels em relação a esse core, incluindo a cópia do braço distante; comparado à G1, todas as diferenças ficam dentro da máscara103 do braço próximo. Não há ferramenta embutida, mudança de apoio, canvas ou pivô.

`arms.png` recompõe o composto exatamente sobre o core. `hands_front.png` é um subconjunto RGBA exato dos punhos/cuffs, sem cabeça/pernas duplicadas. A auditoria preserva todos os46 arquivos do handoff estático G1 e os6 da proposta G0.

## Ferramenta e metadata nativa

Ferramenta E literal40×56, SHA25969ee7cd68f26c16ab0708c7d5bc8d8740d14cad2b8039449f96a3403da338; anchors P14,32/S14,24/aresta24,9,75°. A partição mantém y0..32 à frente e y33..55 atrás, cobrindo a mesma PNG inteira com um transform único. Ordem core−1/braços0/ferramenta10/cauda−10/punhos20. Canvas64, pivô32,60, registro0,0, densidade47/56.

A origem nativa fixa **(28.765583038330078,38.648582458496094)** vem da medição bindZERO existente de QA para a hipótese.433, decodificada para o Vector2 float32 exato. O decimal original, hash do resultado e método estão em `request.json`/`static_fixture.json`. Não houve nova inversão por feet, execução Godot ou ajuste de física. A origem da ferramenta é separada dos pixels medidos P29,39/S36,37.

`static_fixture.json` declara somente a fonte G0 na fase.433 e `authored_inert_preparation=false`. Não fornece clip transacional, ponte, preparo ou intervalo de cobertura. A elegibilidade virtual de QA não é convertida em aceite da arte ou do cronograma.

## Evidências e ressalvas

- `evidence/native_C1_G0_G1_1x.png`/4×: comparação de fontes e ferramenta separada.
- `CPU47_C1_G0_G1_1x.png`/4×: composição CPU rotulada, com contextos vazio/minério à frente/atrás; não é Main/Renderer ou ordenação física real.
- `source_layers_1x.png`/4×: core literal, composto novo, cadeias completas e subconjunto frontal.
- `source_audit.json`: máscara103, cadeia próxima67, distante58/frontal30 literais, palmas opacas, recomposição e subconjuntos exatos, preservação de fontes.

Na leitura autoral estática, o próximo está menos aberto que G1, as duas palmas permanecem abaixo do rosto e o cuff liga a mão à manga. A projeção é compacta em47; merece revisão independente e raster Main antes de aceitar legibilidade final. A posição subpixel da mesma ferramenta produz amostras diferentes na composição CPU; nenhum pixel do cabeçote foi retocado para disfarçá-las.

Não foram executados Godot, importação, GPU, animação, clock, contato, intervalo ou ciclo. A próxima decisão é revisão estática independente. C1→G0→G1→C2, extensão até D2 e retirada126ms continuam abertas.

## Contagem e recibos

Uma fonte única nova; oito keys reais após esta candidata. G0/G1 ocupam duas das quatro vagas de pontes ativas propostas. O teto histórico14 não foi ampliado; duas vagas de extensão restantes continuam sem cobertura demonstrada. Nenhum outro desenho foi iniciado.

Custos:0 jobs de geração,0 incluídas,US$0; três saídas Workbench gratuitas da mesma pose. Composto `aa07d3e7-c0c8-4a7c-8650-6002f17c6354`, braços `e1615f3e-7615-427e-8b2f-274b01788f31`, frontal `2be6f8af-e2d0-4769-9b29-520ec42f7123`. Máscara, receita/delta, recibos e downloads estão nesta revisão. Aguardando parecer independente e coordenação; nenhuma publicação.
