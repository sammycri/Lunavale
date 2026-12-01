# Assentamento NW nativo: proposta inerte

**Uma candidata gratuita de compressão corporal, sem nova AI.** A fonte é o raw02 baixo já lido com a middle (`abd7cfdb…46480`). O Pixen frontal permanece rejeitado e intacto. Esta proposta ainda não executa desenho, atlas, perfil ou motor.

O assentamento deve abaixar cabeça, pescoço, ombros e início do tronco em 1 px contra mãos, antebraços inferiores, quadril e botas que ficam firmes. Isso reduz a distância entre ombros e apoios da cintura; não translada o personagem inteiro nem faz um blink. O desenho precisa parecer peso entrando nos braços, não apenas bob da cabeça. A leitura da candidata real decidirá essa qualidade.

A receita copia todos os pixels de y=0…33 para (0,+1), mantém y=35…63 exatamente no lugar e omite a antiga linha 34, que absorve a compressão. A massa superior contém 472 pixels opacos, a linha omitida contém 19 e a parte inferior contém 484. Cabeça, pescoço e ombros continuam ligados entre si porque movem juntos; a única costura ocorre no tronco/manga/alça entre as novas linhas 34 e 35.

## Costura examinada na fonte

A antiga linha 33 ocupa x=20…36 e passa a ser a nova 34. A linha 35 literal ocupa x=17…37 e inclui a chegada do cuff distante. Sem ajuste, a borda do cuff em (19,35) teria somente ligação diagonal com (20,34). Proponho conservar **um único pixel original de contorno em (19,34), #060303**, que já existe nessa mesma coordenada da fonte. Ele une o contorno superior ao cuff sem mover/recolorir a linha 35 ou inventar pele.

A alça marrom cruza as colunas 32/33 nas duas linhas e continua adjacente após a compressão. Não há um corte de pescoço, ombro isolado ou tira recolorida sobre o dorso. Os dados de cada pixel das linhas 30…37 estão em `seam_observations01.json`; o recorte 12× é somente a fonte literal, não uma prévia do corpo futuro.

## Proteções e limites

A região editável de destino é [0,0]…[63,34]: 2.240 pixels. O complemento [0,35]…[63,63] tem 1.856 pixels RGBA protegidos, sem sobreposição. Abrange as duas palmas, cuffs/antebraços inferiores, cintura/quadril, parte inferior da bolsa, pernas e apoio y=59. LEFT(17,47) #fdb77d e RIGHT(15,40) #fea15b continuam literalmente na fonte; nada será certificado por guia.

O cálculo de guardas prevê 289 pixels RGBA diferentes, bbox [13,9,40,60), 957 pixels opacos e zero alteração no complemento. A imagem perde uma linha de comprimento no tronco e preserva o apoio. Esses valores não são um render ou um aceite de anatomia. Não foi escrito um PNG candidato local: apenas o mapeamento/lista de alterações e seu hash esperado. Python foi usado para ler, medir e calcular guardas; o desenho só poderá sair do Workbench nativo.

O ponto de risco é a curva da manga/contorno em (19,34)→(19,35), além da alça nas colunas 32/33. O QA deve examinar todos os pares de linhas 33→34→35 e a figura completa. Conectividade de alpha não basta: se a linha ficar cortada, o braço fundir ou a ação parecer cosmética, a candidata será retida, sem ampliar a máscara ou fazer retry automático.

## Operação proposta

Consultei `describe draw` do próprio serviço e conferi o formato `pixels` com receitas próprias anteriores. A receita usa cópias nativas inteiras, uma linha-fonte explicitamente omitida e o único pixel de junção da paleta própria. A chave de view `north-west` só identifica a fonte no Workbench; não há espelho, rotação, filtro, rescale ou nova câmera. O preview de uma pose dura 220 ms, coerente com o futuro K3; o runtime não foi alterado.

Teto proposto: **um `draw` gratuito, 0 incluídas, US$ 0, sem retry/fallback pago**. A consulta de documentação foi a única operação de serviço desta preparação; nenhum candidato foi renderizado. Antes do desenho, root e QA precisam liberar exatamente request/recipe/máscara. Se o servidor reportar falha, preservar o status/ID/recibo sem transformar a previsão local em PASS.

Depois de eventual retorno, comparar impacto raw02 | assentamento novo | K4 antigo em 1× e 6×; conferir palmas, costura, alça e postura, além dos 1.856 pixels protegidos e do hash esperado. Só depois vêm montagem com ferramenta, precisão e Main. O contato continua em 140 ms e o total em 475 ms; K0/K1/K4, outras sete vistas, equipamento, ator, alvo e câmera permanecem literais. Nenhuma publicação está incluída.
