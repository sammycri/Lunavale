# E starter — discrepância de volume na família conjunta

23/10/2026. **Há discrepância familiar concreta a corrigir na fonte E, sem invalidar seus aceites focais antigos.** Li os originais GPU001/013/025 da bancada conjunta em1×/2×, os vinte recortes de ferramenta E/W/SW/SE e os contratos do renderer. A cabeça/haste E parecem outra ferramenta maior, particularmente no recolhimento. A conclusão é consistente com `STARTER-VOLUME-001` do [QA conjunto](../starter_family_review01/GPU_QA01/review01.json), SHA `bb474adf…bfabeb0`, mas não finjo ter feito a revisão independente dos73quadros: esta frente diagnostica esses três estados e suas fontes.

O renderer e seu snapshot aplicam **47/56** a corpo e equipamento. Não existe fit por crop ou ganho de escala paraE. As células ampliadas usam o mesmo2×. EmK0, E/W têm rotações com o mesmo módulo0,244978rad; ainda assim E carrega cabeça mais aberta e haste mais longa. EmK4, E conserva exatamente o mesmo raster, enquanto W/SW recolhem uma projeção própria encurtada. A hipótese de ser apenas zoom/rotação da bancada não explica a diferença observada.

| Medida nativa | E K0–4 | W K0/1 | W K2/3 | W K4 | SW K4 | SE K4 |
|---|---|---|---|---|---|---|
| Pixels de aço, sem contorno |84 em cada|28/28|34|32|23|31|
| Bbox apenas dos três tons metálicos |21×9 em cada|14×5/14×5|11×10|11×10|8×7|12×7|
| P→centro aproximado do encaixe |23 em cada|20/19|20,88|14,76|16,55|19,03|
| Última linha opaca depois deP |5 em cada|2|2|2|2|2|

Essas medidas não são alvos para igualar contagens. A posição de encaixe usada na análise é um landmark autoral aproximado, opaco no PNG, **não um socket novo de rig**. O audit registra cada vetorP→encaixe→aresta eP→cauda, orientação e comprimento da pega, bbox do metal, raio/projeção e referências exatas por chave. Há foreshortening legítimo nos ângulos diagonais e sua quantidade não é inferível de uma contagem de pixels. Porém, E usa a mesma cabeça maciça e mesma relaçãoP→encaixe nos cinco quadros; sua largura e haste não se resolvem no recolhimento como na leitura das outras vistas. A massa metálica~3×W ajuda a localizar o problema, não o comprova sozinha.

O controle lateralW, o módulo de giro equivalente na carga e a composição com mãos/oclusão tornam a discrepância visível; o QA conjunto também a observou no ciclo. E tem metal visualmente mais volumoso e cabo aparentemente mais comprido, sobretudo na barra doK4. A solução não é reduzir escala no renderer, espelharW, cortar a PNG antiga, encurtar pela bbox ou puxar origem/aresta para um alvo. A solução proposta é autorar a **ferramenta E nova por projeção**, mantendo o corpo/rig e todos os contratos já testados.

## Fonte nova proposta

Preparar `assets/art/action_v6/mining_east_projection01/` em paralelo à antiga `mining_east_retention01`. Atlas nativo200×56, cinco slots40×56, P14,32/S14,24 e segmentos [0,0,40,33]/0+[0,33,40,23]/−20 em todas as chaves. Body/overlay/palmas/origem/rotação/depth10/flags e timing59858 literais. Secundária ativa nas quatro primeiras, livre emK4. K2/K3 podem usar um desenho igual: pegas/giro/profundidade locais coincidem e o assentamento vem da origem/corpo, sem simular mudança de forma.

Quatro desenhos próprios em cinco slots: carga lateral com duas pontas curvas estreitas, avanço com face ligeiramente fechada, impacto oblíquo com encaixe compacto e recolhimento mais curto em perspectiva. Preservar a assinatura das sete novas vistas e os sete tons próprios. O novo cabo deverá passar pelos grips e terminar somente duas linhas depois da mãoP, atéy34. Posições sugeridas de encaixe14,12/14,13/14,14/14,14/14,18 são guias de desenho, não arestas nem garantia de contato. A ponta longa pode avançar além do encaixe com sua própria curva; não reduzir o objeto inteiro para atingir um número de pixels.

Antes do único render nativo gratuito coordenado, revisar plano/receita/constraints. Depois ler o PNG real para opacidadeP/S, cauda, conectividade, planos metálicos, quatro desenhos/cinco slots e **aresta factual**. Só então bancada/ciclo/MainE e nova revisão conjunta das oito vistas. Ajustar fonte se a perspectiva/contato não forem convincentes; nunca compensar via rig/escala/targetfitting. Fontes/gates E744523 antigos, captura conjunta e pareceres anteriores ficam intactos; o master retido continua bloqueando tiers e reader familiar até novo aceite. Esta frente não executou motor, serviço ou pintura de PNG.
