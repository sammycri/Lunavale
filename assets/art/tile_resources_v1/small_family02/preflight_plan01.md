# Três minérios pequenos — receitas preparadas, sem envio

BL-012.03, 22/10/2026. Copper, iron e crystal1×1 têm receitas nativas próprias,
geometria de desenho e chamadas prontas. Nenhum desenho PixelLab foi solicitado,
PNG produzido, motor executado ou catálogo/perfil atual alterado. O ledger está
em0AI/US$0 e exige liberação visual explícita da coordenação antes do primeiro
`draw` gratuito. A fonte piloto de pedra permanece intacta.

Cada pasta contém `recipe_authored01.json`, `geometry_design01.json` e
`request_pending01.json`. O request contém os argumentos completos da chamada
Workbench, incluindo a receita literal e canvas transparente (`sources={}`).
Não usar geração AI nem importar pixels de outros jogos. Receita preparada é
documentação de autoria, não um recibo de execução ou uma imagem aprovada.

| Fonte | Intenção de massa/material | Apoio planejado | Altura da face planejada |
| --- | --- | --- | --- |
| Copper | Host baixo largo, veios curtos ramificados, brilho terroso interrompido; sem faixa líquida |20,26|10|
| Iron | Massa mais densa/inclinada, topo fechado, placas opacas inseridas; sem U/bacia/aro |20,26|13|
| Crystal | Host facetado, três prismas curtos com raízes cobertas pela frente rochosa; sem pedestal/tampa |20,27|8,5 para a face do host; não mede a ponta dos prismas|

Os valores resultam da intenção de planos e projeção própria, ainda não de um
PNG medido. Não são versões compiláveis: SHA/RGBA continuam nulos e
`compileable_variant=false`. O cristal exige atenção adicional: impacto21 no host
pode ficar baixo em relação aos contatos corporais atuais, em torno de−10/−12
unidades da célula. Depois de desenhar, conferir metal, prisma/rocha e faísca na
mesma superfície real em Main. Não escolher altura para satisfazer uma trajetória
nem mover ferramenta, ator ou alvo.

Canvas40×40 usa escala nominal47/56 e retângulo raster comum34×34; a escala efetiva
do resolver é34/40. Os três suportes têm centroide exatamente no apoio planejado.
A projeção das faces está dentro do suporte, sort está no suporte e impacto na
face. As margens projetadas vetoriais mínimas são0,533/0,305/1px nativo; não são
prova de opacidade, colisão ou conforto. Cobre precisou encurtar uma aresta da face
proposta antes de fechar o cálculo; não houve raster ou operação de serviço.

As quatro combinações das bordas±0,5px de arredondamento X/Y mantêm os envelopes
vetoriais conservadores dentro da célula32×32, inclusive os extremos superior e
inferior. Esse cálculo não mede alfa: o PNG real ainda precisa fornecer bbox,
paleta, hashes, testemunhas de superfície e geometria observada. Qualquer diferença
fica numa nova variante/revisão, preservando a intenção original e a fonte retornada.

Após liberação: enviar uma chamada exata por material, salvar ID/recibo antes de
qualquer repetição e recuperar pelo ID em caso de interrupção. Depois medir os
PNGs, revisar os quatro materiais juntos em1× e ampliação literal, compilar os
metadados reais e passar pelo Main via coordenação. A composição contra pedra
não transporta automaticamente o contato para outra massa/face. Publicação e
variantes grandes continuam dependentes dessa leitura do conjunto.

`source_freeze01.json` preserva os três hashes do piloto; `prepared_hashes01.json`
identifica os pedidos preparados. Custo por fonte:0gerações incluídasAI/US$0,
somente Workbench exato gratuito, sem fallback pago e sem usar ledgers antigos.
