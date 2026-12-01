# Diagnóstico escalar float64 — resolve D norte, altera C1 leste

**A inversão escalar float64 não pode substituir globalmente o bind com os dados atuais.** Ela elimina as10 divergências da D norte nas438 origens, mas cria7 divergências na C1 leste, onde o bind atual passa nas403 origens da coordenação. A retenção permanece; não houve alteração de contrato ou runtime.

`attempt01/` preserva os dois conjuntos completos, código, log,71 fontes/snapshots iguais antes/depois e auditoria. O diagnóstico headless terminou sem warnings/erros no checkpoint `321d3ceebf2071bd9030fb110bd94d0e074449b3`. Vetores e matrizes são arrays numéricos com precisão completa. `summary.json` confere a reprodução das438 origens do diagnóstico anterior e das403 origens E do root na precisão efetiva de Vector2.

A fórmula testada, por eixo, foi literalmente `pivot-reg + localTip/SCALE - R(rotation)*(working_edge-grip_primary)`. `localTip/rotation` vieram de `Stroke.sample` sobre uma cópia do mesmo Stroke com origem ZERO. `sin`, `cos`, divisões, diferenças e produtos foram escalares `float` de64 bits; somente o resultado final foi convertido em Vector2. Não foi lida a primária intermediária Vector2 produzida por Stroke.sample para reconstruir a proposta. Rotação visual, working tip e dados físicos continuaram os da amostra mundial original. Sockets e autoria ficaram constantes em todos os casos.

| Conjunto | Casos | Divergências do bind atual | Divergências escalares | Origens nativas escalares literalmente iguais à autoria |
| --- | --- | --- | --- | --- |
| D norte fixa, fase.20 | 438 | 10 | **0** | 438/438 |
| C1 leste fixa, fase.40 | 403 | 0 | **7** | 0/403 |

Na D, o resultado escalar antes de Vector2 é **(32,037481527867506;24,960191038778134)**. Ao converter, torna-se **(32,03748321533203;24,96019172668457)**, exatamente a autoria D decodificada. Todos os438 comandos efetivos passam a coincidir, sem epsilon e sem novas divergências. A amostra local da ponta é exatamente(0,−37).

Na C1, a ponta local fornecida pelo perfil é **(19,139476776123047;−16,192825317382812)**. A inversão escalar retorna **(29,99999851162176;37,0000006729048)** antes de Vector2 e **(29,999998092651367;37)** depois. Assim, altera o inteiro autoral X=30 em uma ULP para baixo; Y permanece37 após a conversão. A diferença nativa X é−0,0000019073486328125. Mesmo pequena, muda a origem raster da ferramenta deX=1 paraX=0 nos7 casos277..283, todos com feet.x **2,1785714626312256** e feet.y entre **19,8034725189209** e **19,80367088317871**. Os comandos autorais e do bind atual continuam iguais nesses casos.

O perfil E `trajectory_proposal02/profile.gd` deriva sua ponta com operações Vector2 a partir da origem nativa autoral; a ponta já chega quantizada antes da inversão. A diferença observada é compatível com essa operação não ser reversível exatamente em todas as representações — isso é uma explicação apoiada no código e nos valores, não uma autorização para corrigir o perfil. No N, a ponta inteira(0,−37) preserva os dados suficientes para a fórmula escalar recuperar a origem autoral. Os dois percursos não podem ser tratados como equivalentes sem uma decisão explícita sobre representação/quantização.

Houve zero mutações dos Strokes/amostras mundiais e zero diferenças na working tip retida em ambos os conjuntos. Não foi executado solver de colisão, Main, GPU ou relógio de gesto. Nenhuma alteração em arte, sockets, ferramenta, perfil, registro, corpo, tolerância, MiningPose, Renderer, Stroke, helper ou catálogo. A matemática escalar é um insumo diagnóstico; o hold D/Main e a mudança global permanecem sem liberação técnica a partir destes dados.
