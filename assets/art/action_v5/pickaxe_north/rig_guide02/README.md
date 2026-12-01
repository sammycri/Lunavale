# Guia N02 — hipótese rígida, família 0,42 s

21/10/2026. A fonte N aceita como insumo estático foi usada inteira, sem desenhar corpo/ciclo ou trocar seus anchors. A guia mostra um caminho autoral único e a oclusão contra o idle N original completo. Não é uma ação corporal ou contato aprovado.

## Caminho fixado antes dos recursos

`trajectory.json` e `candidate_profile.gd` definem duração **0,42 s**, janela ativa **0,20..0,50** e direção N. Os ângulos não são recalculados para um alvo. O estudo preliminar de 0,60 s em `../rig_guide01` foi descartado por divergência com o contrato da família; não teve captura ou integração.

| Fase | Ponta relativa aos pés | Rotação | Uso |
| --- | --- | --- | --- |
| 0,00 | (2, -26) | -15° | Porte/preparo inerte |
| 0,08 | (10, -35) | 20° | Levantamento inerte |
| 0,16 | (9, -40,5) | 40° | Preparação lateral alta, inerte |
| 0,20 | (0, -37) | 8° | Primeiro nó ativo, r25 |
| 0,35 | (0, -28,5) | -10° | Ativo intermediário, r16,5 |
| 0,50 | (0, -20) | -25° | Próximo r8, somente hipótese de estudo |

Posição e ângulo são lineares entre os nós. A ponta real é o metal opaco `(13,11)`; a primária é `(14,22)` e a secundária `(17,18)`. Há um único transform rígido da fonte N, sem mudar comprimento/escala por frame ou colocar o ponto físico em outro lugar. O erro entre o anchor transformado e a ponta de `MiningStroke.sample` ficou abaixo de 0,0001 pixel em todos os registros.

O raio de trabalho é a distância de `ponta+(0,12)` aos pés. O preparo alto ultrapassa r25 **inertemente**; apenas os dois segmentos ativos são sujeitos a contato. O candidato usa os métodos reais `MiningStroke.capture`, `sample` e `visual_time` após a liberação da coordenação. Não reimplementa o retorno: ele inverte todo o prefixo atingido até a chave0, inclusive preparo. Não há waypoint novo de retirada.

## Cadeias e ressalva corporal

A auditoria densa de **10.001 amostras** não encontrou cadeia 2D inalcançável. Mantém pivô corporal `(32,60)`, registro N `(0,2)` e pés fixos. Os ombros do rig são hipóteses com deslocamento autoral do tronco de **+5 pixels lógicos X**; os comprimentos esquerdo/direito vêm separadamente da referência E, não são somados como um único braço.

As menores folgas até a extensão máxima são **0,7771 pixel nativo no braço direito em0,20** e **1,0537 no esquerdo em0,50**. São margens estreitas. Cada lado usa um ramo de cotovelo constante (`left=+1`, `right=-1`), sem trocar solução para encaixar um minério. Esses comprimentos e linhas não aprovam anatomia, mangas, palmas ou naturalidade das dobras.

O bitmap corporal permanece o idle N inteiro, sem deslocar tronco, recortar braços ou abrir transparência. A hipótese de inclinação está **somente nos ombros/articulações da coluna diagnóstica**; a referência antiga não representa a futura pose inclinada. Todas as colunas mantêm o registro original e a densidade exata47/56. Esta bancada de desenho não chama `Main.draw_character` nem demonstra a ação no controlador; o registro completo está em `../evidence/rig_guide02/result.json`.

## Composição e sequência

Os quatro campos1× usam a mesma pose: vazio, recurso junto da base, recurso distante e rig diagnóstico sem alvo. Os recursos N são desenhados antes do ator porque seu apoio fica ao norte dos pés. A ordem é **recurso → ferramenta inteira atrás do corpo → corpo inteiro opaco**. Não há partição da ferramenta, overlay final sobre o mundo/UI ou marcador substituindo o cabeçote.

O cobre próximo fica em `(0,-5,25)` relativo aos pés: base máxima em y0, meia altura do ator5 e folga explícita0,25. O distante acrescenta15 pixels, ficando em `(0,-20,25)`. São posições de composição estabelecidas depois do caminho. A guia não caminha, não consulta `World`/LOS e não prova a tolerância física dessas origens.

O vazio completa o prefixo; a coluna próxima demonstra um preset de impacto no último nó0,50 e a distante no primeiro nó0,20. **Esses presets não são contatos medidos.** Apenas demonstram o hold e a retirada compartilhados. O atributo `active` de uma pose durante o retorno não significa consulta ativa; o relógio de ação já está depois do fim ativo, e não há consulta de alvo nesta guia.

`review.mp4` contém **90 quadros, 30 fps, 3 s, 960 × 540**. São duas repetições de1,5 s: espera inicial0,25 s, relógio de ação0,42 s e pausa restante. Dez PNGs estáticos mostram seis nós autorais e quatro relógios de retirada. Os recortes2× do filme ampliam os próprios campos1× por nearest-neighbor; as pranchas derivadas preservam os pixels1×.

## Leitura observada

Inspecionei os stills0,16/0,35/0,50 e os quadros consecutivos8..21. O metal emerge à direita do cabelo/ombro e continua parcialmente visível no golpe e no retorno; o primeiro nó retorna pelo preparo alto, em vez de saltar ao porte. Não há ocultação total do metal nas amostras capturadas. A contagem de cores de aço, ausentes no corpo e no cobre, encontrou no mínimo **25 pixels visíveis no filme** e **23 no still exato0,50**.

A ponta central e boa parte do cabo ficam ocultas pelo tronco/cabelo. A leitura é estreita: um fragmento metálico visível não certifica que o jogador entenderá um golpe pesado. O idle também encobre a maior parte do minério: nos stills de mesma pose restam53 pixels de cobre próximo e36..71 do distante, medidos pela diferença de campos iguais. Isso é resultado da fila N e da silhueta antiga, não motivo para promover a ferramenta ou recurso inteiro à frente.

**Veredito autoral: insumo para revisar uma pose corporal N mínima; não aceite de gesto final.** Precisamos ainda de inclinação real, mãos nos dois grips, conexão dos braços e oclusão normal dessa pose. Caso o gesto autorado fique ilegível ou as margens não sustentem a anatomia, é necessário revisar a hipótese de rig/vista; não mover o ator ou ampliar a área de contato. A correção local gratuita da ferramenta não foi usada automaticamente.

## Verificações e proveniência

38 verificações headless,465 de captura e14 da auditoria de evidência passaram. As18 fontes medidas coincidem antes/depois e com snapshots integrais. Fontes normais, candidato E, fonte PNG N e `project.godot` foram preservados. A captura final não tem avisos/erros.

O primeiro preflight passou, mas usava `Image.load_from_file(res://...)` e produziu dois avisos sobre PNG original em exportação. Relatório/explicação permanecem como `headless_attempt01_direct_res_path.*`. A leitura final usa o caminho absoluto globalizado para declarar explicitamente uma bancada local de bytes originais, sem importar/reescrever o projeto. Isso não certifica empacotamento/exportação.

Pedido/ID/receita do bitmap continuam no ledger original da vista. Esta guia não gerou arte: **0 incluídas, US$0**, nenhuma compra ou nova correção Workbench. GPU encerrada e liberada após a captura; documentação/análise posteriores usam somente os arquivos já salvos.
