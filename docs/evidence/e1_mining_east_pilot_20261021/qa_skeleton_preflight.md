# Pré-envio QA — guia de cinco poses E

21/10/2026. **Favorável ao primeiro envio experimental da revisão2**, dentro do custo confirmado pela coordenação/serviço. É uma proposta de skeleton para gerar corpos próprios com mãos vazias; não é arte aprovada nem prova anatômica. Nenhum job ou motor foi executado por esta revisão.

| Documento examinado | SHA256 |
| --- | --- |
| Guia revisão1, retida e substituída antes do envio | `2a0cd5dac420a43d0262b0a107d49d22da5763dc9d26ed558de2f23abf441079` |
| [Guia revisão2](skeleton_request_proposal.json) | `e602d4b62e8de2346350815df2270da13cd5589dc7a715f14df26567d05c295d` |
| [Brief revisão2](pose_brief.md) | `92a4144dbb3e0a68ce3c0f76cb0e8549955f9dbb926a322bb580a879940d13d6` |

Li o pedido, os18 labels do idle e os cinco conjuntos normalizados/nativos; conferi também a fonte própria e a montagem estática G0 já examinadas no [plano QA](qa_plan.md). Abri a prancha privada base+braços da referência para confrontar a direção da atuação: carga alta, descida, joelho frontal elevado no pós-golpe. Essa prancha não contém roupas/ferramenta/cenário completos e não foi copiada para esta pasta.

## Correção estrutural anterior ao gasto

Na revisão1, emE2, o cotovelo próximo ficava a≈1,05px da palma distante e o distante a≈0,71px da primária. Os antebraços se cruzavam, com juntas quase coincidentes às pegas opostas. Isso podia induzir cuffs/mãos trocados mesmo com distância rígida de8px correta. A coordenação identificou o mesmo risco; o designer inverteu os ramos IK emE2/E3, sem mover palmas ou ferramenta.

Na revisão2, E2 usa cotovelos próximo(26,767;34,985) e distante(43,174;30,313), afastando-os das palmas opostas em14,27/14,05px. EmE3, os valores são(28,209;37,183)/(44,446;33,103), com16,00/10,30px. As cadeias agora propõem antebraços separados de modo legível, removendo a ambiguidade previsível. Essas distâncias não certificam a anatomia do resultado; não se adotou uma tolerância anatômica universal.

## Conferências e limites

- Os18 labels são únicos no primeiro quadro e em cada pose; os cinco arrays do request coincidem com os normalizados nativos/64 e ficam no domínio0…1. Os cinco hashes de fontes do JSON foram recalculados e permanecem iguais ao before/after.
- Janelas0–100/100–140/140–180/180–400/400–475ms, total475ms e único efeito no início deE2 aos140ms correspondem à meta nominal. O corpo normal do jogo não foi retimado por esta proposta.
- Cabeça, ombros, quadril e joelhos variam; E3 levanta a perna distante mantendo a próxima como apoio. E4 recompõe o idle e declara a mão distante livre (`secondary_active=false`), sem inventar uma segunda pega.
- Pivô(32,60), registro(0,0) e fonte64×64 permanecem fixos. Pontos dentro das botas são guias de ankle/apoio, não prova de sola no chão no bitmap a gerar.
- As duas palmas dos quatro primeiros guias respeitam os anchors da ferramenta própria a8px. EmE0, a palma distante é projetada/possivelmente oclusa atrás do cabelo: **não se exige pintá-la sobre a face**. Oclusão coerente pode ser válida; alpha opaco não revela a localização de uma junta oculta.
- A ferramenta separada pode ultrapassar o canvas corporal: sua arestaE0 chega a y≈−1,80 eE1 a x≈59,61. A montagem posterior precisa margem suficiente, sem cortar o cabeçote nem deslocar o corpo para fazê-lo caber. O pedido não desenha ferramenta no corpo.
- As rotações são hipóteses para a PNG própria, não certificação pelo renderer da referência. Retorno deE4 para idle e desaparecimento da ferramenta no fim da ação serão julgados no ciclo: ocultá-la por uma transição de estado declarada não é, por si só, um defeito; perda durante o arco ou corte de camada é.

Não identifico outro bloqueador estrutural que justifique gastar uma geração exploratória anterior a este primeiro lote de cinco corpos. Recomendo **um envio**, se o serviço confirmar no máximo3 incluídas/US$0 dentro do teto6 da coordenação. Não é aprovação de retry automático ou expansão de direções.

Os PNGs retornados deverão passar pelo gate visual em1× antes de integração: identidade, peso de tronco/quadril/joelhos, membros conectados, oclusão da mão distante, apoio e mãos vazias reais. Se o modelo não representar o esforço ou produzir braço/face ilegíveis, o resultado ficará retido mesmo seguindo todas as coordenadas. Os testes de rig e o fluxo de contato só vêm depois desse exame. E1 e BL-011.05 permanecem abertos.

## Adaptação textual do envio

Na conferência final, a coordenação informou que o serviço recomenda descrever a atuação pelos skeletons. É compatível com este gate usar `action: mining strike` e limitar `description` à aparência/identidade do herói, mãos vazias e ausência de ferramenta, fundo e texto. A adaptação não deve alterar a fonte idle, os18 guias do primeiro quadro, os cinco arrays da revisão2, o canvas64×64, o seed ou `no_background`. Os hashes do guia e brief acima foram reconferidos antes desta recomendação e continuam iguais. O request efetivamente enviado deve guardar seu próprio recibo/hash, pois a redação curta difere do rascunho congelado. Esta revisão não executou o envio.
