# Ponte oeste — primeiro piloto proposto

Recomendo **um piloto de cabeça/ombros sobre W0 literal**, sem autorar agora uma ponte universal ou um lote. A intenção do giro é comum às saídas W0/W4; o bitmap corporal e sua ligação de apoio não podem ser herdados. W4 continua como linha de autoria própria, a rever depois desse primeiro resultado. Isso não fixa a quantidade final de poses nem tempos.

## Volumes a transicionar

- **Cabeça/cabelo:** conservar mechas, paleta e volume reconhecível enquanto a orientação passa do perfil ao3/4. O idle expõe mais frente e aumenta a largura aparente; não basta pôr a cabeça final sobre o pescoço antigo. O crescimento da silhueta e a recuperação de altura precisam parecer uma pose desenhada, sem escala ou deslocamento do canvas.
- **Rosto/pescoço/gola:** nariz, olho, mandíbula e inserção no pescoço devem concordar com a rotação parcial da cabeça. A gola não pode ficar no perfil antigo sob uma face já frontal. O piloto deve ser uma orientação intermediária legível, não metade de cada referência colada.
- **Ombros/peito/roupa:** mostrar abertura parcial do ombro e do peito até a postura mais voltada à câmera. A alça deve continuar sobre o mesmo plano da roupa e a bolsa manter seu lado; não surgir inteira apenas no último quadro. As mangas precisam chegar às mãos relaxadas existentes, sem inventar outro movimento de braço.
- **Quadril/pernas/botas:** preservar o apoio de origem durante esse primeiro estudo do topo. O pequeno giro final também pode mudar sobreposição e luz das pernas; essa diferença não está resolvida por manter a última linha opaca. Se o apoio/rotação do quadril exigir novo desenho, reter e apresentar esse escopo antes de expandir o piloto.

## Por que W0 e W4 não são o mesmo corpo

W0 tem registro(0,1), W4(0,2), idle(0,0), todos literais. Em coordenadas registradas, as posições alpha dos seis pixels inferiores coincidem, mas28 desses50 pixels têm RGBA diferente. Na faixa y−16..0 relativa aos pés há8 posições alpha e111 posições RGBA diferentes. Isso localiza diferenças desenhadas de volume/oclusão; não identifica anatomicamente qual perna sustenta peso.

Portanto, não recomendo usar uma ponte completa de W0 em W4 por conveniência. Planejar a ideia comum de giro com duas bases próprias é mais seguro que transportar o corpo pelo registro. **Somente W0 é o piloto proposto agora.** Uma futura variante W4 deve partir de seus próprios pixels e registro e passar por sua própria comparação; não está autorizada nem contada como pose pronta. Se depois houver evidência visual de convergência para uma pose realmente comum, essa decisão pode ser revista, sem converter o presente estudo em cobertura.

## Fonte e restrições do piloto W0

Base: `res://assets/art/motion_v3/hero/walk/left/00.png`, canvas64×64, rect integral, pivô(32,60), registro(0,1), densidade-base56. Referência final: idle/left original, preservado. Não editar os PNGs normais, a resolução do catálogo, o registro de W0/W4/idle ou os oito candidatos retidos.

Máscara proposta: cabeça/rosto/orelha, pescoço/gola e os pixels necessários de ombros, peito, alça e parte superior das mangas. Como limites iniciais de planejamento, topo em x16..46/y3..30 e ligação de tronco em x21..44/y25..43; **esses retângulos não são permissão de pintura**. Antes de qualquer edição, o autor deve apresentar a lista exata de pixels/regiões permitidos, excluindo quadril, cinto/roupa inferior, pernas, botas, mãos e cuffs protegidos. O exterior da máscara e todo o corpo inferior devem permanecer RGBA literais de W0. Nenhum recorte, arraste de bloco, tween, espelho, escala ou alinhamento por bbox/sola/cabelo.

Se a nova inserção de ombro não puder chegar aos cuffs protegidos com anatomia convincente, o piloto falha esse limite; informar a necessidade de outra máscara, em vez de deixar uma manga separada ou ampliar silenciosamente. A metadata de mão não autorada do walk não será tratada como palma medida.

## Gate mínimo, antes de controlador

Entregar a pose isolada e a sequência de chaves **W0 literal→piloto→idle literal**, nativas1×/3× e CPU47 claramente rotulada, com recortes de cabeça/gola/ombros/alça e botas. A leitura deve reduzir o salto de orientação/volume nos dois lados, sem mudar a identidade ou criar uma nova propulsão. Conferir também W4 ao lado dessa proposta somente como comparação diagnóstica, sem declarar sua ligação aprovada.

Junto das imagens, conservar fonte/hashes, máscara aprovada antes da edição, delta e prova de RGBA exterior/core inferior literal. Integridade não substitui julgamento artístico. Só após esse gate a coordenação decide se uma pose basta para a intenção visual, se precisa outra ponte, qual o ritmo e se haverá prova temporal/controlador. Não há timing, faixa de start_phase, contador de poses resolvidas ou candidato novo neste plano.

A ponte final não aprova os prefixos O0/O4/O5, especialmente a retração R5→W5 já retida. Oito controladores continuam sem autorização. Esta proposta é documental/CPU: sem pintura, job, Godot, mudança de idle normal ou publicação.

Fontes e medições: `../diagnostic01/resolved.json`, pranchas de chaves/botas, parecer em `../independent_review01/README.md` e `source_measurements.json` deste diretório. O índice diagnóstico fechado permanece intacto.
