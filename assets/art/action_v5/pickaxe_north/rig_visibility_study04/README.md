# N04 — visibilidade/IK contra a pose real, somente CPU

21/10/2026. Estudo entregue para decisão da coordenação, **sem adotar trajetória, gerar arte ou alterar a pose N0,45 bloqueada**. O corpo avaliado é `contact_phase045/contact_body.png` real, incluindo braços traseiros, e não o idle. A ferramenta continua a fonte N original rígida; pés, pivô32,60, registro0,2 e ombros+5 não se movem.

`study_contract.json` declarou quatro leis de ângulo antes de medir visibilidade: baseline N02−10°→−25°, controle neutro0°→0°, giro pequeno descendente+5°→−5° e giro+20°→0°. São escolhas autorais comuns para todo alvo, sem varredura de ângulos ou seleção por frame. Todas usam **a mesma ponta mundial verdadeira do N02** entre fase0,35 e0,50, r16,5→8. O working edge continua o metal13,11; origem e dois grips são reconstruídos rigidamente desse ponto. Nenhuma máscara de novo cabeçote foi inventada ou contada como arte.

## Limite do modelo raster

A análise geométrica reproduz a ponta Godot de0,45 com diferença menor que0,00001 px. A estimativa CPU de raster nearest usa origens/canvas arredondados como o renderer, mas **não reproduz exatamente a captura**: prevê6 pixels de aço no baseline0,45; o PNG Main mediu5. Esse check permanece `false` em `analysis.json`, sem corrigir arte ou deslocar amostragem para forçar PASS.

Por isso os números abaixo são **estimativas comparativas**, não novas capturas, limite formal de erro ou prova de que um cabeçote está reconhecível. Não extrapolar o viés de1pixel como garantia em outros ângulos. Um fragmento de15 pixels também pode continuar ilegível. A oclusão é calculada pelo alpha opaco da pose real, com ferramenta atrás de todo o corpo; não foi promovida camada, aberto torso ou usado novo deslocamento de cabeça.

## Tabela resumida

As cadeias foram amostradas10.001 vezes por lei no intervalo.35..50. A visibilidade foi estimada em63 fases, incluindo os extremos naturais de QA informados pela coordenação. Todos os casos fecham **por comprimento 2D** nesse intervalo; os dois ramos de cotovelo de sinal fixo permanecem contínuos numericamente. Isso não aprova anatomia, palmas ou gesto pesado.

| Lei | Aço estimado0,45 | Faixa estimada.35..50 | Folga mín. E/D nativa | Erro palmas0,45 E/D px | Reusa pose? |
| --- | --- | --- | --- | --- | --- |
| N02 | 6 | 4..12 | 1.054/4.602 | 0.417/0.395 | Somente o estático |
| Neutro0→0 | 16 | 8..16 | 1.374/1.119 | 3.024/2.098 | **Não** |
| Pequeno+5→−5 | 15 | 8..19 | 1.268/1.803 | 3.024/2.136 | **Não** |
| Giro+20→0 | 11 | 9..21 | 1.374/1.119 | 4.010/2.791 | **Não** |

## Compatibilidade com as mãos reais

**Nenhum dos três giros alternativos pode reutilizar esta pose congelada na fase0,45.** Embora as cadeias abstratas tenham comprimento suficiente, os novos grips deixam de coincidir com as palmas já desenhadas. A tabela mede o erro contra os mesmos pontos corporais realmente rasterizados; o limite atual do renderer é2 px. O baseline reproduz os erros conhecidos≈0,417/0,395 px. Não se deve só trocar sockets/metadata e afirmar que o desenho acompanhou.

Com a ponta mundial e duas palmas fixas, a transformação rígida é geometricamente restringida. Fazer outra rotação mantendo artificialmente as palmas antigas mudaria a ponta verdadeira ou soltaria a pegada. Uma opção futura exige autoria real dos braços/palmas traseiros nos novos pontos, após autorização. Não requer deslocar mais o torso ou trazer aço à frente; a possibilidade de anatomia e leitura ainda precisaria de nova prova estática.

## Amostras de visibilidade

Valores de pixels lógicos estimados de aço não encobertos. Os nomes das leis e a malha completa estão em `analysis.json`. A coluna N02 tem somente **uma** referência GPU real nesta pose: fase0,45=5, diferente do modelo6.

| Fase | N02 estimado | Neutro | Pequeno | +20→0 |
| --- | --- | --- | --- | --- |
| 0.350000 | 6 | 8 | 12 | 13 |
| 0.375000 | 7 | 9 | 10 | 13 |
| 0.396410 | 5 | 13 | 16 | 15 |
| 0.400000 | 4 | 13 | 17 | 14 |
| 0.425000 | 9 | 15 | 15 | 11 |
| 0.445731 | 7 | 16 | 16 | 13 |
| 0.450000 | 6 | 16 | 15 | 11 |
| 0.475000 | 10 | 14 | 17 | 13 |
| 0.500000 | 10 | 11 | 15 | 11 |

## Proposta concreta para revisão, sem execução

A alternativa **giro pequeno descendente+5°→−5°** é um insumo razoável para revisar porque conserva uma descida de ângulo, tem folgas abstratas mínimas1,268/1,803 nativas e aumenta a área estimada de aço na máscara atual. Não foi escolhida por maximizar uma pontuação e não está aprovada. Na fase0,45, seus grips nativos seriam primária`(33,3195;41,7606)` e secundária`(36,2019;37,6750)`, contra os atuais`(36,7019;40,7889)` e`(38,1529;36,0041)`. O corpo congelado não pode ser reaproveitado sem redesenhar as palmas/antebraços.

Uma eventual proposta de perfil manteria todos os pontos da ponta N02 e só sugeriria ângulos de meio/próximo+5/−5. **Este diretório não contém tal perfil executável.** Antes de autorização de arte, é necessário revisar a hipótese autoral e auditar também o prefixo0..0,35, que mudaria ao trocar o nó intermediário, além do retorno compartilhado. Esta tabela não certifica a ação completa nem permite publicar N04.

Uma vista diferente do cabeçote poderia ser uma alternativa artística futura, mas não foi desenhada, simulada por pixels inexistentes ou declarada viável aqui. O working edge, escala e comprimento atuais não foram alterados. O estudo antigo de raio4 permanece descartado, pois as aproximações naturais N atuais passaram no QA.

## Proveniência

Dez entradas medidas antes/depois permaneceram idênticas. Os PNGs da pose/ferramenta, N02, receitas, ledger e capturas anteriores não foram alterados durante este estudo. Nenhum solver, contato, caminhada, input, GPU ou job foi executado. Custo0 incluídas/US$0.

O estudo tem índice próprio. O check raster6≠5 é uma limitação aberta explícita; não se apresenta uma bateria integral verde. O resultado útil é a separação entre comprimento viável, oclusão estimada e **pegada real incompatível** — nenhum desses fatores pode substituir os demais.
