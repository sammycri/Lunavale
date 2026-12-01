# Rega norte — duas poses próprias, fonte01

Entrega de **dois stills starter para revisão**, preparar e inclinar/regar. Não é ciclo completo, integração Main, outros materiais ou publicação. A expansão norte foi liberada pelo gate E×4Main05 (`66282422102e34d55c56a434fcddb4a73125d40ff906a49a85d19a778ed4409a`). Corpo, PNGs e perfil da famíliaE permanecem byte a byte intactos.

## Identidade e anatomia

Base atual: `motion_v3/hero/idle/up/00.png`, fonte64×64, pivô32,60, registro0,2, densidade56→47. Esse contrato foi adotado desde o início; não se usa a alternativa pivô32,58/registro0,0. Cabeça/orelhas superiores, faixa e parte central do casaco e apoio inferior preservam o RGBA visível e o alpha do idle. Somente braços/mãos e as superfícies reveladas ao removê-los foram autorados. Cabeça é a camada superior, mantendo o cabelo sobre o membro que passa à frente do ator no espaço mundial.

A mão direita segura a região opaca da alça superior do regador. A esquerda sustenta a lateral/alça, na frente do tronco e portanto parcialmente oculta nesta vista de costas. Cada palma possui12pixels opacos na fonte; após a oclusão restam3pixels da secundária no preparo e1na inclinação. A prancha diagnóstica remove o oclusor para que as duas pegas possam ser inspecionadas, sem transformar esse diagnóstico no composto aprovado.

## Regador norte e água

As duas projeções foram desenhadas manualmente no Workbench: cilindro, tampa/abertura elíptica, alça superior, pescoço encurtado e rose/bico apontados ao norte. A projeção inclinada estreita a abertura e altera a relação entre corpo, alça e bico. Não se gira nem redimensiona o bitmapE para fabricar norte; ambos os stills têm rotação2D zero. A paleta metálica é a própria do regador starterE.

O bico fica nos pontos nativos do ator47,23 e47,18. O contato é o ponto do chãoQ25, em32,28.212766647338867 sob o contrato32,60/REG0,2, e não coincide com o bico elevado. A água ilustrativa é desenhada **antes de todas as camadas de corpo, cabeça e ferramenta**. A cabeça e o corpo ocultam naturalmente a parte do fluxo que passa atrás deles. Nenhuma gota é sobreposta ao cabelo/rosto para forçar visibilidade. Uma quarta coluna técnica mostra o caminho completo sem oclusor, explicitamente separada do composto final.

As fontes nativas vêm de três jobs Workbench manuais gratuitos: ferramenta01, corpo01 e correção técnica do preview corpo02. Zero geração paga, zero pintura local. A primeira composição com polígonos transladados diferia em três pixels de borda da ferramenta independente; `source_attempt01` conserva o diagnóstico e exportação parcial. Corpo02 usa os pixels exatos do mesmo canN nativo para eliminar essa diferença. O regador original e sua geometria não foram alterados. O exportador apenas concatena os arrays RGBA nativos para atlas; não ressampleia nem pinta.

## Gate proposto

`source_checks02.json`:39conferências de fonte sem falhas. `rig_stills01/fixture.json` usa seis camadas corporais64×64, uma textura de equipamento com as duas projeções e pegas rígidas. Nenhum braço exige recorte fora do canvas. `review_watering_north_stills01.gd` usa somente o compositor normal e leitor público do idle, sem Main, Game transacional ou injeção de catálogo.

O coordenador deve importar os sete PNGs do rig e executar o compositor primeiro sem GPU, depois com `--capture`, nas pastas inéditas do handoff. A matriz numérica tem12poses (dois stills×três origens fracionárias×duas alturas). A captura compara idleUp normal, preparar, regar com oclusão e diagnóstico sem corpo, todos com47px. Também salva os recortes literais ampliados4×. As fontes do canN são mostradas ampliadas separadamente.

Somente após revisão nativa e óptica independente dos dois stills será iniciado o ciclo norte. O relógio420/210 e a janela de água210–290ms são contratos futuros preservados, não alegações de playback destes dois quadros de apresentação. Main, outros materiais, sete vistas restantes e publicação continuam dependentes dos gates completos.
