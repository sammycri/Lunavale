# W0 — desenhar o giro do corpo em duas pontes

23/10/2026. **Plano de desenho, sem pintura ou integração.** Mantém a decisão de chegar ao idle oeste atual. A [fonte anterior foi retida](../../../../../docs/evidence/e1_tile_alignment_20261022/qa_W0_bridge_native01_review.md): o rosto gira, mas manga/tórax continuam verticais e a abertura de ombro/pelve acontece no idle. Os407 deltas e o pin de sola não tornam essa atuação convincente.

## Decisão visual

Proponho **duas poses próprias**, A“abrir o giro” e B“receber o giro”, entreW0 e o idle. Não é prova de que uma única ponte seria impossível: é uma decisão de encenação para separar dois acontecimentos visíveis. **A deve mudar peito/ombro/pelve**, além do rosto; **B deve terminar a abertura do corpo e recolher o braço**, deixando para o idle apenas o assentamento curto. Uma cabeça diferente sobre outro tronco de perfil reprovaA. UmaB que deixe abrir todo o ombro no idle reprovaB.

Nenhum tempo foi definido. Alongar um hold não faz parte da solução. Cada ponte tem baseW0 literal, canvas64², pivô32,60, registro(0,1), escala-base56; o idle continua com registro(0,0). A compensação de um pixel entre fontes está contida nesses registros existentes, não em deslocamento novo de corpo, chão ou câmera. Não copiar o bitmap do idle paraB nem normalizá-lo porbbox.

## Guia para o desenhista

Coordenadas abaixo são **corredores de desenho**, não juntas anatômicas medidas. Sempre intersectar cada região com os mesmos1.130 pixels permitidos da máscara. Não preencher retângulos ou transformar o envelope em silhueta. As regiões sobrepostas significam inserções que precisam ser desenhadas juntas.

| Região nativa | Pose A — abrir o giro | Pose B — receber o giro |
|---|---|---|
| Cabeça/rosto, x18..43/y4..22 | Conservar coroa/tufos e paletaW0. Franja, face e orelha acompanham um giro moderado; a revisão antiga de cabeça é referência de identidade, sem colar sua cabeça no corpo. Manter olhar para oeste | Aproximar a abertura da face do idle, conservando altura/volume e a coroa já reconhecível emA. O último corte não deve introduzir outra cabeça nem deslocar a nuca |
| Pescoço/gola/ombros, x23..40/y23..31 | Abrir a gola clara em cunha oblíqua no lado frontal; separar esse plano do couro. O ombro próximo precisa ganhar uma pequena tampa curva/lateral, em vez de ser a continuação vertical da cabeça. O ombro distante pode ficar parcialmente oculto | Mostrar a tampa do ombro e a inserção da manga na orientação quase final. A fronteira da gola e do tórax já deve estar aberta como plano3/4; não deixar uma tira de camisa que se alargue inteira só no idle |
| Peito/alça, x23..42/y29..40 | Transformar o tórax estreito em dois planos: frente voltando para a câmera e lateral mais escura. O couro deve acompanhar esse giro e mudar de inclinação/espessura por perspectiva; não engrossar uma faixa vertical lisa para sugerir volume | Chegar perto da largura/projeção do peito do idle sem copiar seus pixels. Frente clara da camisa, couro e jaqueta precisam continuar distinguíveis. Fechar a transição de material nesta pose, antes do idle |
| Braço próximo inteiro, x31..41/y28..45 | Desenhar ombro→cotovelo→cuff como cadeia curva: cotovelo aproximadamente(35,35), cuff(34,42). Uma quebra escura curta no cotovelo e mudança do plano iluminado dão dobra real; não uma manga retangular até a mão | Cotovelo aproximadamente(36,35), cuff(35,42), em direção à posição visual do idle. Recolher a manga por rotação/relaxamento, conservando comprimento aparente do braço e uma dobra legível. Não transladar o conjunto inteiro para o lado |
| Cuff/palma, x31..39/y39..46 | Cuff envolve o antebraço e a palma continua ligada imediatamente abaixo. A mão acompanha o braço; não reaproveitar sua posição antiga congelada enquanto muda a manga | A palma chega à posição quase final junto ao quadril, com cuff orientado ao novo braço. Nada de pele isolada ou mão surgindo só no último quadro |
| Braço distante, x23..29/y29..42 | Se aparecer, desenhar só o trecho anatomicamente contínuo desde a inserção distante, atrás do tórax. Não criar um cluster claro avulso para fingir segunda mão | Preservar a ocultação coerente. Não é obrigatório expor a mão distante nem inventar sockets certificados |
| Cintura/pelve, x23..41/y40..47 | Abrir um plano frontal curto no cós e girar o volume do quadril junto do tórax, com pequena diferença angular natural. Separar as duas coxas pela roupa/sombra; não manter a mesma coluna estreita deW0 | Chegar à largura/ordenação das coxas do idle dentro do envelope. A cintura/alça/bolsa acompanha o corpo, sem surgir ou trocar de lado no endpoint |
| Joelhos/pernas, x21..39/y45..53 | Redesenhar as inserções das duas pernas a partir da pelve girada. A perna próxima continua sobre a bota ancorada; a distante orienta o joelho na direção da abertura, sem levantar para outro passo | Terminar a orientação dos joelhos e a sobreposição das calças. Idle não deve trocar qual perna está à frente nem fechar um grande vão de uma vez |
| Botas, x21..39/y47..58 | Mudar planos do peito do pé e cano junto com a perna; não apenas recolorir a bota antiga. Manter as cinco solas fixas e o apoio existente. A distante gira sua projeção, sem transladar a bota inteira ou fazer novo impulso | Aproximar a orientação do idle pela forma do cano/peito/toe dentro da máscara. Na próxima emenda deve restar só assentamento pequeno. Não arrastar a sola próxima ou inventar opacidade abaixo de58 |

O novo ombro/peito deve ser visível já emA na leitura1×. Os alvos aproximados de cotovelo/cuff servem para quebrar a manga vertical rejeitada; não são sockets, medidas de profundidade ou posições rígidas a satisfazer sacrificando anatomia. Se o desenho natural precisar de outro corredor ou dos pixels protegidos, parar e apresentar o conflito antes de ampliar a máscara.

## Camadas da futura autoria

Exportar cada pose em duas camadas complementares64²: `body_core` (cabeça/pescoço/tórax/pelve/pernas/botas e braço distante) e `near_arm` (braço próximo completo, cuff e palma). Remover do core os pixels cobertos pelo braço autorado, sem duplicar a manga. As duas camadas devem recompor exatamente o PNGcomposto; o complemento protegido e as cinco solas se verificam **no composto**. Sem arma/ferramenta e sem runtime novo: a separação serve à revisão da anatomia, não aprova rig.

Primeiro autorarA e julgar se o ombro, peito e pelve giraram de fato com a identidade correta. Só então autorarB com o objetivo explícito de terminar essa abertura. LerW0→A→B→idle em1× e ampliado, com os registros acima. Não aprovar por contagem de pixels; os críticos são a cadeia do braço, planos do torso, continuidade da roupa e conservação da perna/sola. SeA já mudar demais ouB ainda não mediar o giro, reter precisamente a pose responsável.

## Restrições e gates

A [máscara herdada](../whole_body_bridge_plan01/proposal.json) continua exata:1.130 permitidos,2.966RGBA protegidos, solas(27..31,58) comRGBA(6,3,3,255), sem nova opacidade emy59..63. Não mudar idle/dash, câmera, direção lógica, pivô, registro, altura ou identidade para facilitar a ponte. O envelope não garante anatomia viável; o pin é uma restrição2D, não prova física de carga.

Este lote não pinta, gera imagens, usaWorkbench, define timing, cria candidato`run_stop`, executaGodot, integraW4 ou aumenta cobertura. [drawing_contract02.json](drawing_contract02.json) fixa as fontes, a máscara e intenções acima para revisão da coordenação; não aprova pixels futuros. Depois da autoria eQA próprios, haverá decisão temporal e só então controlador real. As38 pendências de parada não são encerradas por este plano.
