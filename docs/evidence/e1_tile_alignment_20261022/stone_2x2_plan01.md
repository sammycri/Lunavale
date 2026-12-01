# Pedra própria 2×2 — receita pronta, desenho bloqueado pelo gate dos pequenos

22/10/2026, BL-012.03. Preparação independente, sem execução de arte ou motor.
O snapshot69 já terminou e a coordenação liberou gravar somente receitas e
metadados no novo sibling. Nenhuma operação PixelLab, PNG ou GDScript foi escrita.
O desenho continua dependendo de liberação explícita após o contato dos três
minérios pequenos em Main; este plano não antecipa esse aceite.

## Autoria concreta

Destino: `assets/art/tile_resources_v1/large_family01/stone_2x2/`.
`recipe_authored01.json` já contém o desenho nativo completo, com canvas80×80,
planos/polígonos/cores e fraturas de1pixel. `request_pending01.json` contém os
argumentos completos do `draw` gratuito, com fonte transparente, mas está marcado
`PREPARED_NOT_SUBMITTED` e `drawing_authorized=false`.

A peça é um matacão único largo e assimétrico: crista traseira longa e quebrada,
três planos superiores conectados de áreas desiguais, lado esquerdo escuro, frente
central inclinada e lado direito profundo. O contorno tem um ombro traseiro mais
extenso e uma queda frontal deslocada. Nenhuma parte é uma cópia ampliada,
espelhada, rodada ou repetida da pedra pequena. A paleta/luz/densidade são as da
pedra própria aprovada; todas as coordenadas de massa e planos são novas.

A receita separa host, planos frontais, topo e fraturas. Estas últimas são marcos
para a futura autoria de desgaste em BL-019, sem produzir dano, quebra ou drops
nesta etapa. Os pequenos, suas fontes e seus metadados continuam congelados.

## Geometria autorada antes do PNG

| Dado | Proposta de desenho, ainda não medida em pixels |
| --- | --- |
| Reserva |2×2:64×64 unidades; um ID, um HP e uma transação |
| Canvas |80×80 nativos, sem escala individual |
| Raster comum |67×67 após arredondar80×47/56; escala efetiva67/80=0,8375 |
| Apoio / centroide do suporte |40,45 /40,45 |
| Sort |40,68, perto da frente do suporte; não o fundo do canvas |
| Âncora de impacto do perfil |40,31, dentro da face; para o2×2 o adapter usa os pontos por célula |
| Altura autorada da face |11,725 unidades:14pixels entre plano central31 e apoio45, na escala0,8375 |
| Envelope vetorial conservador |`[5,9,77,75)`; não é um bbox de alfa medido |
| Origem de pixels |Nenhuma; receita original de polígonos/path sobre transparente |
| Custo |0geraçõesAI/US$0, apenas Workbench exato gratuito |

Não se adotou12 como altura global. O valor deriva da relação do plano central
com a base desta massa baixa e larga; o PNG retornado precisa confirmar a leitura
do volume e sua superfície. `geometry_design01.json` preserva essa intenção,
SHA/RGBA nulos e `source_png_exists=false`. Não é uma variante compilável.

O suporte tem doze vértices em pares simétricos ao redor de40,45; a silhueta e
os planos permanecem assimétricos. A face é ampla e oblíqua, não um retângulo
sintético. Sua projeção vertical de14pixels fica inteiramente no suporte. Sort
fica no suporte e o impacto na face. O alfa real será medido após desenhar, com
testemunhas de superfície e correções apenas em pixels reais, como nos pequenos.

As quatro combinações extremas de quantização±0,5X/Y deixam o envelope dentro
da reserva64×64. O eixoX tem empate real em40×0,8375=33,5; o eixoY traz o offset
normal de45×0,8375=37,6875. Ambos seguem o mesmo retângulo fixo para desenho,
apoio, face, sort e efeitos. O envelope previsto tem extensão maior que32 nas
duas dimensões; um canvas80 vazio ou uma pequena esticada não atenderiam isso.

## Quatro pontos do adapter integrado

Foi lido `scripts/resource_cell_feedback.gd` e seu consumo em `Main.mining_preview`.
Para tamanhos maiores, a política vigente é projetar o centro da célula congelada
somando o mesmo offset raster e subtraindo a altura; se necessário, limitar ao
segmento mais próximo da face. Empates mantêm a primeira aresta autorada. O
helper não autoriza dano nem consulta ator, arma, RNG ou posição alternativa.

As contas abaixo são previsões vetoriais da receita, com a reserva centrada em0,0.
O offset raster comum soma-se aos dois lados e cancela na conversão para nativo.
Após o PNG, recomputar tudo sobre a face observada; não preservar esses números
à custa de deslocar a pedra, a face para vazio, o ator ou a ferramenta.

| Célula local | Centro lógico relativo | Projeção nativa | Clamp nativo previsto | Deslocamento pelo clamp, mundo |
| --- | --- | --- | --- | --- |
|0,0|−16,−16|20,8955;11,8955|21,5109;13,9467|1,7935|
|1,0|16,−16|59,1045;11,8955|58;14|1,9905|
|0,1|−16,16|20,8955;50,1045|21,5692;48,6224|1,3635|
|1,1|16,16|59,1045;50,1045|58,7201;49,6240|0,5154|

Os quatro resultados são distintos no plano, mas isso não aprova faísca ou golpe.
Os cantos superiores têm o maior deslocamento previsto e merecem leitura do
cabeçote/contorno/partícula em Main. A ordem dos vértices fica registrada para
empates. Arte real inclinada ainda não é a fixture retangular já validada.

## Próximos gates, na ordem autorizada

1. Root conclui o contato real dos três pequenos e libera explicitamente esta
   operação. Só então enviar o request preparado, persistindo ID/recibo antes de
   qualquer repetição e recuperando o mesmo resultado em caso de interrupção.
2. Recuperar PNG nativo, NPZ e receita do servidor sem rastereditar por Python.
   Medir alfa/RGBA, apoio, superfície, altura e sort no resultado real. Preservar
   fonte1×1 e todas as fontes anteriores; qualquer correção vira sibling/revisão.
3. QA e coordenação leem a pedra única em1× ao lado da pequena, com a mesma
   densidade e câmera, antes de Main. Reprovar cubo, botão, massa de quatro cópias,
   piso plano, corte artificial de plano ou perspectiva divergente.
4. Root compila a variante2×2 real e prova cada uma das quatro células pelo mesmo
   ID/HP: input/LOS, efeito/custo únicos, pontos de apresentação distintos, contato
   e faísca visíveis, depleção e passagem liberando quatro células sem liberar parede.
   Testar a reserva real na mina, inclusive AStar/rota, não só a arena exterior.
5. Revisar aproximações naturais, oclusão, tiers/taxas e repouso. O sort novo exige
   caminhadas realmente acima/abaixo de sua frente; offsets antigos±4 de uma pequena
   não comprovam automaticamente os dois planos da grande. Nada de writes no ator
   depois da aproximação para fabricar uma captura favorável.

O piloto não altera gerador/save nem publica catálogo. Distribuição determinística,
rotas, identidade/HP parcial/removidos e migração seguem o plano e as dependências
de BL-012.03. As próximas orientações2×1/1×2 e materiais grandes não são obtidos
por transformar esta imagem. E1 e o feedback inteiro da mina continuam abertos.

## Decisão posterior da coordenação — ramo independente da pedra

O texto anterior registra a dependência adotada durante a preparação e continua
preservado. Depois, a coordenação liberou expressamente **somente a pedra2×2**:
a própria pedra1×1 já tinha gate Main em8vistas×4tiers e controle de88RGBA
pixel-igual após o adapter por célula. Os gates dos novos cobre, ferro e cristal
continuavam necessários para os respectivos materiais, sem bloquear esta fonte
de pedra. A liberação não autoriza versões maiores desses outros materiais.

A operação nativa foi executada uma vez, sem fonte importada, com ID
`e14de411-76da-4514-9363-5f850d7ebc69`,0geraçõesAI/US$0. O pedido executado,
retorno, PNG, NPZ, receita e medidas estão no sibling `stone_2x2/take01/`.
`request_pending01.json` e `geometry_design01.json` continuam sendo os registros
históricos preparados, sem substituir a fonte ou a geometria agora medida.

O pacote congelado `source_handoff01.json` identifica a variante pending e a
prancha nativa, ao lado da pequena e do herói, com todos os pixels visíveis
originais preservados. A cópia Workbench normaliza somente o RGB oculto de2878
pixels alpha0 do herói; a fonte original não foi alterada. A ampliação4× é uma
inspeção retornada pelo servidor, com título e fundo, e não uma fonte RGBA.

`stone_2x2_world_analysis01.svg` mostra a escala nominal47/56, a reserva64×64,
os quatro pontos por célula e as geometrias autoradas. Seus overlays e escala
são apenas analíticos: não constituem captura Godot ou prova de contato. O PNG
de produção mantém80×80 nativos e o próprio retângulo raster67×67.

O PNG real tem bbox `[5,9,76,74)`,3706pixels opacos num único componente,
quatro camadas NPZ com composto exato e1949amostras opacas na face. O centroide
do suporte é40,45, e o alfa cabe na reserva nas quatro combinações±0,5X/Y.
Altura11,725 é uma decisão de volume da fonte, não uma medição3D recuperada de
imagem plana. Root executou separadamente o gate compilador real com483checks
favoráveis; isso não substitui o gate visual nativo nem o contato Main.

O risco artístico registrado para a revisão independente é a faceta clara
central e os planos frontais convergentes poderem lembrar um painel esculpido.
Não há aprovação artística emitida pelo autor. Primeiro NativeQA, depois Main
com todas as células e abordagens reais; nada de publicação ou estadosE2.

## Retenção nativa01 e sibling02

QA-LARGE-STONE-01 reteve a fonte01: circuito claro central em25–49/32–48,
inset escuro32–45/35–45 e frentes emV quase concêntricas32–58/51–68 com
inset34–51/56–65. A massa era própria/conectada e a transferência íntegra,
mas a leitura nativa lembrava um medalhão. Essa retenção não foi contornada com
fissura decorativa ou ajuste no ator. Fonte01, NPZ, receitas, variante, pranchas
e handoff continuam idênticos; `ledger_frozen_take01.json` preserva o ledger
contemporâneo de4operações gratuitas.

Root autorizou a revisão de forma completa em `take02/`,0AI/US$0. A receita
original revisada usa20comandos sobre transparente: ombros traseiros desiguais,
contorno quebrado, plano claro aberto à esquerda e frentes cujas arestas chegam
a alturas diferentes do contorno. A operação é
`199703cc-b32b-45a8-b15b-96c7d6565337`; o novo PNG tem3565pixels opacos num
componente, quatro camadas NPZ com composto exato e1612amostras opacas na face.
Não há clone, ampliação, espelho ou recolor da pedra pequena ou da retida.

O suporte e a face são novos e foram medidos no novo PNG. O centro40,45,
altura autorada11,725 e retângulo comum67×67 continuam decisões desta massa;
nenhum vértice vazio foi mantido por conveniência. `variant_pending02.json`
é pending/fixture=false. O freeze está em `source_handoff02.json`; a prancha
`take02/comparison_native02.png` compara pequena, retida01, revisada02 e herói.
`stone_2x2_world_analysis02.svg` apresenta a grade64 e o perfil nominal47 apenas
como análise. NativeQA e, depois, compilação/Main12pares continuam gates próprios.
O ledger cumulativo tem8operações exatas gratuitas e nenhuma geraçãoAI/paga.
