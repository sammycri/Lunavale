# QA dos corpos originais — sete vistas, rodada01

21/10/2026. **Favorável à medição de palmas e montagem experimental dos35corpos**, com uma correção gratuita e literal em derivado deO03 antes das máscaras. Não é aceite de pega, ferramenta composta, animação noMain, tiers, sensação em tempo real ou publicação. QA não gerou arte, não modificou PNGs e não executou motor.

Vi as cinco poses em sequência espacial de cada vista em tamanho nativo1× e ampliação4×, por inspeções separadas das pranchas Workbench abaixo. A sequência espacial permite avaliar poses e continuidade proposta; não simula a cadência real nem equivale a assistir um vídeo. Os sete idles próprios já haviam sido comparados no preflight. Não usei o nome da pasta como prova de orientação, nem o skeleton como prova de uma palma visível.

| Vista / pasta | Prancha literal de cinco células64×64 | Parecer dos corpos e limite concreto |
| --- | --- | --- |
| N / `up` | `32b6408b-6a52-4f9e-bc7a-8a27795102d6` | Costas coerentes, carga/avanço altos com uma mão distinguível acima do cabelo. Contato/seguimento ocultam mãos pelo corpo; levantamento da perna no seguimento e recuperação apoiada legíveis. Pode montar, sem certificar palma escondida. Ferramenta oculta em pose precisa de motivo fixo explícito. |
| S / `down` | `e1857ce6-9928-40dd-9b4a-fe58d256d855` | Duas mãos altas vazias na carga, rosto próprio de frente, cabeça/tronco abaixam no golpe, joelho dobra e pé distante sobe no seguimento. Recuperação volta ao apoio. Pele e cuff próximos no contato devem ser medidos separadamente. |
| O / `left` | `c0710ce7-f543-4f25-96cf-4143aef13e06` | PerfilO, carga alta, mãos abaixadas no contato/seguimento e reação de tronco/joelho, recuperação próxima do idle. Um pixel marrom solto à direita deO03 bloqueia partição literal do raw sem registrar limpeza do derivado. Não exige nova geração. |
| NE / `up_right` | `60fa5339-1d34-43cc-94cc-d2549e847e13` | CostasNE com orelha/braço à direita e faixa/bolsa assimétricas preservadas. Carga e avanço altos, contato/seguimento à frente direita do corpo; mãos sobrepostas/parciais, não duas palmas automaticamente certificadas. Pode medir e montar com oclusão coerente. |
| NO / `up_left` | `7106da8e-4dac-4763-b9be-e30962d8e9cf` | CostasNO, sem reaproveitar um espelho deNE. Carga/avanço altos, braço próximo legível sobre corpo; região de contato/seguimento concentra mãos/cuff em projeção. Não vejo terceiro punho, mas a segunda palma não pode ser inventada onde os pixels não a distinguem. |
| SE / `down_right` | `0ab597d5-f0b9-448d-b744-ab0d6a3bc478` | Três quartosSE, dois punhos altos, rosto desce no contato/seguimento e joelho/pé distante transferem apoio. Sem ferramenta pintada. Na pose de contato a manga creme não deve virar socket de pele; medir a mão real. |
| SO / `down_left` | `4de29a57-b1e2-471f-846f-771703df277d` | Três quartosSO com bolsa própria, carga alta e reação clara de tronco/pernas. Mãos de contato/seguimento próximas, porém membros seguem para as mangas de maneira visualmente coerente; a montagem terá de preservar essa leitura. |

As sete vistas mantêm cabelo castanho, roupa teal, camisa clara, calça/botas marrons e câmera superior coerente com as fontes. Há movimento corporal além dos braços; as intensidades diferem por projeção. Não vejo ferramenta/cabo/cabeçote pintados no corpo, rosto frontal indevido nas vistas de costas, membro extra ou deformação estrutural que exija retake desta rodada. A montagem ainda poderá revelar falha de alcance, esforço ou oclusão: esse parecer não obriga aceitar uma ferramenta que só encaixe por esticamento, deslocamento do corpo, mão inventada ou desaparecimento sem causa.

## Integridade própria dos35originais

Executei somente o utilitário analítico[qa_raw_components.ps1](qa_raw_components.ps1), que lê PNGs comSystem.Drawing e grava somente[qa_raw_components.json](qa_raw_components.json). Recalculei os35SHA256 e comparei com `raw01/downloads.json` de cada vista: zero divergências. Os hashes antes/depois são idênticos. Os35canvases são64×64 com alpha somente0/255. A lista completa de hashes, pixels opacos e componentes está noJSON; não duplico aqui os35valores.

Único componente isolado encontrado por conectividade8: `body/left/raw01/03.png`, SHA256`012e945d872cefd4fcd8ea1ccbabf35d5b466845a91c686aa7efb2be9c18fc09`, possui912pixels conectados do corpo e1pixel em **(58,35),RGBA(142,111,73,255),#8e6f49ff**. A posição foi confirmada por leitura própria após a suspeita visual. Está fora do corpo e é visível na ampliação. Recomendo derivado gratuito com esse único pixel transparente, preservando raw, SHA original, recibo e diferença literal. Depois, provar que a partição recompõe o **derivado limpo**, com a limpeza de1pixel declarada; não alegar reconstrução intacta do raw original. Conectividade por si só não prova anatomia nem autoriza limpar outras formas.

## Próximos gates, ainda abertos

1. Medir palmas efetivamente desenhadas; declarar secundária inativa quando oculta/indistinguível. Não mover um socket para pele que não existe.
2. Validar máscaras complementares sobre a fonte exata atribuída, sem recolorir, criar mão, apagar face ou mover braço. A exceçãoO03 é o derivado de limpeza acima, não uma permissão geral de edição.
3. Montar ferramenta curta rígida, quatrotiers, nas cinco chaves de cada direção, em56/47px: pegas, cabo após a mão, escala do cabeçote, rosto e solas livres, profundidade coerente. `authored_occluded` precisa de evidência espacial por pose.
4. Validar noMain dois ciclos, vazio/minério e partições naturais,30/60/144Hz, contato140 ou190 conforme política própria, duração475, idle e interrupções. Revisar quadro/tempo e vizinhanças; teste numérico não substitui o olhar.

O ledger lido confirma21incluídas cobradas em sete jobs de3, de teto42,US$0. Este gate não autoriza gastar automaticamente as21restantes. O pilotoE congelado não foi alterado nem reavaliado como parte destes35raw.
