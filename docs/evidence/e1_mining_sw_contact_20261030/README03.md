# SW K2 — reparo anatômico03, fonte apenas

O02 foi formalmente retido por `SW-GROUND02-ANATOMY01`: a composição47px parecia um busto sem pernas/apoio, embora rig e um fragmento de45pixels estivessem corretos. A fonte02, seus39pins e a revisão `independent_source_review01/review01.json` permanecem intactos. **03 ainda precisa de ensaio nativo e revisão artística independente.** Não há Main/ciclo/tier ou publicação.

## Referência completa e reparo

A referência de identidade03 é o `candidate.png` SW normal, previamente verificado como composição visível exata de **body_base + hands_front** do K2 publicado. Nenhuma camada normal é descartada antes de identificar rosto, bolsa, pose e apoios. O43pixel inferior da antiga camada frontal não é tratado como uma máscara anatômica pronta: inclui mão/cuff/contornos. O erro02 não é corrigido recolando um fragmento ou chamando pixels marrons de pernas.

No Workbench gratuito foram reconstruídos pelve, duas coxas dobradas, dois joelhos, duas canelas e duas botas distintas. As botas têm solas no plano nativoY60, com apoios separados à esquerda/direita do pivô. O tronco inclina em direção às pegas, o quadril fica entre os apoios, e a cabeça SW própria é copiada inteira e transladada(-3,+5), sem espelhar SE. Alça e bolsa próprias acompanham o tronco. O contorno, a articulação e a sensação de peso precisam ser julgados no composto47px; os nomes das peças ou suas contagens não aprovam anatomia.

Job final `3eb7f2a2-c1dd-475b-9589-abeae537b760`: duas vistas com os **mesmos comandos e ordem**. A primeira produz o corpo normal03 e mãos; a segunda exporta as partes separadas apenas para atribuição de pixels e diagnóstico. A soma ordenada RGBA das partes é literalmente igual ao corpo de runtime. Não há pintura raster local nem IA paga; PNGs são codificação literal de NPZ nativo. O primeiro draft de partes381a… fica documentado em `parts03_draft_visibility.json`; o joelho próximo ficava totalmente coberto, e a ordem de desenho foi corrigida antes do gate.

## Rig e fontes preservados

O helper SW já validado tecnicamente permanece idêntico. Canvas64×96, pivô32,60, registro0,0, densidade56→47, contato Q25 `(10.937244815719861,81.06275518428014)`, origem da ferramenta `(23.817938512255985,65.47148423236558)`, ângulo−2.6 e palmas `(24,65)/(18,70)` são literais02. O próprio PNG de mãos03 é byte a byte igual ao02. A picareta SW publicada conserva arquivo, crop, segmentos, alfa e todas as pegas; não foi esticada ou movida por contexto.

Não se alterou R2, binding, World, Core, minério, normal ou regra de dano. O renderer normal continua recusando este domínio estático como `noncanonical_contact`. O composer de revisão valida apenas uma fonte autorada SW K2, não autoriza alcance, contato com pedra real ou gameplay.

## Prova no composto e próximo gate

`source_checks03.json`:16 verificações de export/rig/composição. `preflight03.json`:112 verificações de autor, sem falhas, incluindo02intacto, referência integral, identidade, dois apoios, fonte/atlas e mesmas tolerâncias F32. As partes exigidas sobrevivem à composição completa do corpo e à amostragem prevista54×81; isso é condição estrutural, não aceite artístico.

O sucessor `review_mining_sw_ground_contact02.gd` mantém as três frações reais47px, adversários, pins,2×/4× literais e diagnóstico sem corpo. Acrescenta linha/cruzes de apoio em coordenadas fixas, atrás do personagem. As partes de origem recompõem o corpo exatamente; em cada viewport original, o harness mede quais pixels das cadeias de pernas permanecem após a oclusão efetiva da ferramenta e das mãos e confere seus RGBA no **PNG final**, não apenas nos layers crus. O relatório declara que presença de pixels não basta para avaliar legibilidade humana.

Entrega congelada: `handoff03.json`,73pins. Root executará check-only/import/headless02/GPU02 e outro revisor abrirá os compostos47px/2×/4× para decidir se há agachamento humano, quadril/pernas conectados e duas botas apoiadas. Só um parecer favorável poderá liberar MainK2. O vão com a pedra, ciclo e tiers continuam fora deste gate.
