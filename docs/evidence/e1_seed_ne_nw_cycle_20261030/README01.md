# Ciclos próprios de semeadura NE/NW — fonte01

Pacote de dois ciclos próprios11chaves320/160ms para revisão nativa. Nenhum Main individual novo,nenhum engine executado pelo autor,nenhuma publicação ou conclusão E1.

Cada direção mantém literalmente os seus stills aprovados263/0:K3 aos80ms é a retirada na bolsa;K5 aos160ms é a mão aberta. Todas as seis camadas desses dois quadros foram comparadas byte a byte com as fontes nativas aceitas. K0/K10 são o idle real atual completo,sem mover a cabeça,roupa,pés,pivô ou registro. NE e NW usam64×64/P32,60/REG0,0,densidade56 e apresentação47; não herdam o REG0,2 específico do N.

Os sete quadros articulados restantes foram desenhados manualmente no Workbench gratuito. NE mantém a mão da bolsa do lado distante e seu arco de lançamento à frente do corpo,frequentemente oculto pela cabeça/corpo; NW tem braço/retirada/recolhimento próprios do lado exposto. Nenhum mirror automático,nenhum transplante de N/E,nenhuma rotação de uma mão desenhada para outra vista,nenhum ajuste ao alvo. Cabeça/face,pés,mão oposta e base/bolsa fora da articulação permanecem literais.

A disponibilidade booleana afeta apenas o grão S original8×8(seis pixels). K3 usa plano perto da bolsa;K4 usa plano distante;voo160..250 é distante. Os comandos são efetivamente ordenados antes de Renderer.draw_commands. Ponto inicial vem do socket de liberação fixo da direção,landing é Q25 diagonal a partir dos pés e registro,arco visual4px em47 parametrizado. Não há Game,terreno,estoque,custo,evento ou seleção de alvo nesses presenters. O corpo de estoque0 é idêntico ao disponível. Uma camada presente não significa que seus pixels devam atravessar cabeça/corpo para ficar visíveis.

Leitores validam SHA/schema/tipos de toda a fonte antes de usar seus campos,conservam8texturas fortes e não reabrem PNG a cada quadro. São cinco planos corporais mais grão separado;nenhuma ferramenta fictícia. Os APIs `prepare/draw/texture/snapshot` seguem o contrato dos presenters S/E/N,para futura integração única da família depois dos gates das vistas restantes.

Por direção,a galeria cobre132composições(11chaves×3pés fracionários×2alturas×2disponibilidades),limites de chave1µs antes/exato,intervalo de voo e igualdade dos comandos corporais com estoque0. Há sete imagens GPU previstas:prancha11poses actual47,crops literais2x e4x,comparação disponível/stock0,diagnóstico distante sem corpo,crops4x desse diagnóstico e normalidle/K0/K10. Diagnóstico inclui K4pinçado oculto e quatro momentos de voo;é isolado e rotulado,sem alterar a aparência normal. As ampliações são crops96×96 do mesmo viewport,nearest,sem redesenhar ator em94/188. Bookends comparam RGBA nativo54×54 exato com o normal.

224checagens de raster passaram(112por vista),incluindo GIF11quadros320ms,stills exatos,bookends,grão original e identidade.348checagens estáticas passaram,sendo54pins dos stills/protegidos anteriores também comparados. Compilação,importação,render nativo e aceitação óptica dependem do coordenador e de outro agente;esses números não substituem engine.

## Execução e gate

Somente projeto original `C:/Users/Sammy/Documents/ChatGPT/Lunavale Game`. CLI completa no handoff para cada direção:

- NE: `res://tests/review_seed_northeast_cycle01.gd`;pastas fresh `test-results/e1_seed_ne_cycle_20261030/{headless01,gpu01}/native`.
- NW: `res://tests/review_seed_northwest_cycle01.gd`;pastas fresh `test-results/e1_seed_nw_cycle_20261030/{headless01,gpu01}/native`.

Rodar headless e GPU com janela em foco. Pasta existente é recusada;preservar falhas e usar nome sucessor em repetição. Aborto de configuração produz setup_abort01;somente report01 sem falhas mais QA independente pode sustentar o gate.

Revisor:11poses de cada vista em47,anatomia/cintura/bolsa/recolhimento,fidelidade dos stills e bookends,ordem física de grão/mãos/corpo,nenhum pixel sobre cabelo,corpo stock0 idêntico,visibilidade real nas capturas em vez de contadores,diagnóstico claramente separado. A liberação e parte de NE K4/K7 podem ficar ocultas fisicamente;abrir o diagnóstico para inspecionar a fonte sem promover essa exibição ao jogo.

Depois do gate de ambos ciclos e das vistas restantes,seguir para integração única da família no controlador. Não abrir duas matrizes Main parciais nesta etapa. S/E/N,stills NE/NW,Core966,Game,manifestos e projeto permanecem intocados.
