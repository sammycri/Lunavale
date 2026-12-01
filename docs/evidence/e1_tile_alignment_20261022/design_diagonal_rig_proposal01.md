# NE/NW: mãos observadas e duas hipóteses de composição

Só medições e metadados; nenhum perfil/renderer/Main foi executado nesta frente. As duas uniões de atlas autorizadas já estão congeladas e literais, uma operaçãoFREE por vista/0AI/US$0. Nenhum pixel corporal/equipamento foi repintado. O gate atual decide composição experimental, não contato/gesto completo.

**A é a preferida:** mão esquerda do personagem na extremidade do cabo em todas as fases e nas duas vistas; a direita é a pega superior em direção ao cabeçote. NEleft é distante, NWleft é próxima. Não troco a identidade por posição conveniente. No impacto as duas mãos observadas sustentam Nshort, cuja separação de âncoras é5px. Não imponho8px do canonical_east nem uso cuff dourado como pele.

Observações críticas reais:

- NEK2: esquerda distante44,20#f38743 e direita próxima45,25#fac891. A orelha fica em40,20 e foi excluída.
- NEK3: esquerda distante47,23#fcad6d e direita próxima46,28#f8c17d. O cuff dourado está abaixo, em31/32; não é a testemunha de palma.
- NWK2: esquerda próxima19,26#fdb77d e direita distante19,21#fea15b. A orelha está em23,19; o cuff19,27#d5b363 não foi selecionado.
- NWK3: esquerda próxima18,29#fdb77d e direita distante17,24#fea15b; orelha22,20 foi excluída.

| Vista/chave | PrimáriaLEFT | Vista e giroA | SecondaryRIGHT ativa | Erro secundário nativo estimado |
|---|---|---|---|---|
|up_right/0|[41, 23]|canonical_east 39.806°|True|0.18975032409334608|
|up_right/1|[42, 24]|canonical_east 45.000°|True|0.4852813742385685|
|up_right/2|[44, 20]|north_short 131.820°|True|0.0990195135927869|
|up_right/3|[47, 23]|north_short 154.440°|True|0.09901951359278202|
|up_right/4|[22, 38]|north_short -20.000°|False|None|
|up_left/0|[18, 17]|canonical_east 49.399°|False|None|
|up_left/1|[17, 19]|canonical_east 54.462°|False|None|
|up_left/2|[19, 26]|north_short -36.870°|True|0.0|
|up_left/3|[18, 29]|north_short -48.180°|True|0.09901951359278621|
|up_left/4|[21, 45]|north_short -90.000°|False|None|

Carga0/1 usa canonical_east e o impacto/assentamento usa a mesma Nshort nas duas direções. Isso mantém a mesma geometria de origem nas duas diagonais, com encurtamento da haste por projeção. Não prova igualdade de tamanho aparente: a ocultação pode expor parcelas diferentes da lâmina, e o renderer deve julgar se alguma parece miniatura. Nas duasK2 a distância nativa grip→working_edge é a mesma√122≈11,045; a lâmina Nshort tem faixa nativa ampla, apenas a projeção da haste é curta. Scale56, tier, PNG/âncoras/segmentos e tolerância permanecem originais. Os giros vêm do par de mãos/guia corporal, não de um alvo.

**Limite importante deA no NE0/1:** a mão esquerda está oculta. As novas guias41,23 e42,24 são inferências autorais para a extremidade atrás de cabelo/pescoço, abaixo da mão direita observada; diferem dos punhos enviados aoAI40,12/41,15, que não são visíveis no retorno. Uma cadeia distante26,25→33,26→41,23, depois27,25→34,27→42,24 é alcançável sem pele sobre o dorso, mas não foi certificada pelo PNG. Isso é hipótese explícita para o renderer, nunca uma palma observada ou garantia anatômica. Se a composição não convencer, fica retida; não se moverá ator, alvo, cabo ou corpo para sustentá-la.

No NW0/1 só a primária esquerda é observada. A direita distante continua oculta/inativa; sua guia original apenas orienta a carga. EmK2/K3 ambas são observadas/ativas. NEK4 mantém LEFT oculta junto ao quadril distante e solta a mãoRIGHT; Nshort−20° tenta recolher atrás do corpo. NWK4 mantém LEFT real21,45 e soltaRIGHT; Nshort−90° carrega o cabeçote à esquerda. Nenhuma flag apaga a lâmina: visible=true em todas as fases, depth−10; o próprio corpo deve produzir a oclusão. Recuperação e eventuais resíduos dependem de leitura real.

**B é comparação, não integração preferida:** uma única mão próxima observada ancora canonical_east durante todas as fases. A mão distante fica declarada livre/inativa, inclusive quando visível. NEgiros−15/15/55/70/90; NW−60/−90/−125/−140/−90. Esse arco oferece uma contraprova de ferramenta plena descendente e tamanho idêntico entre diagonais, mas não sustenta a exigência de duas mãos: o outro punho pode parecer solto. Não aceitarei o baixo erro primário como prova de sucesso dessa alternativa. Não renomeei uma mão distante como próxima.

Os arquivos `hand_measurements01.json` preservam cor/coordenada/identidade e vínculo manga/cuff. Os `observations01.json`/`clip_patch_handoff01.json`/`source_handoff01.json` contêmA pendente, na baseff618. `rig_single_hand_alternative01.json` contémB, sem perfil próprio nem execução. Nenhum dado usa alvo, mapa ou posição do ator.

As estimativas em `rig_estimates01.json` apenas leem centros de pixels e região superior da ferramenta, sem gerar PNG composto; não substituem o renderer47/56. O fullbody está correto somente se a ferramenta atrás permitir a leitura desejada. Se o cabeçote precisar passar entre braço e torso, a hipótese fullbody fica retida; não inventarei partição/flag para esconder erro. Fonte aceita isoladamente continua sem aceite de rig, contato ou ciclo.
