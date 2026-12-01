# Semeadura NE/NW: duas poses próprias por vista

Autoria manual gratuita no PixelLab Workbench. São4poses de fonte,**não são ciclos**. O autor não executou Godot, não altera o jogo normal e não assina sua própria revisão independente.

As duas vistas preservam seu idle real64×64/P32,60/REG0,0. A diferença de registro em relação ao norte REG0,2 é intencional e vem do catálogo atual, não de ajuste visual. Densidade56 e apresentação47. Cabeça/rosto e pés permanecem literais; não há espelho automático de N/E nem transplante de face. A mão oposta e a bolsa copiada da fonte são preservadas. Ombro,cotovelo,palma pertencem a cada vista e estão conectados no raster.

NE usa a mão esquerda do lado da bolsa que aparece à esquerda/far. A retirada é visível junto à bolsa; o braço de liberação passa no plano distante,oculto pela cabeça/corpo quando apropriado,e emerge à direita. NW usa a mesma lateral anatômica da bolsa,agora near/mais exposta; a retirada chega à bolsa e a liberação se abre à esquerda. Os dois desenhos diferem em pontos,recortes,underpaint e mão aberta; não são reflexos.

O grão é o original S8×8(seis pixels opacos),em camada separada. Disponibilidade booleana governa apenas grão apresentado; pose/corpo não dependem de estoque. Em liberação,o grão está no plano atrás da cabeça/corpo. O ponto Q25 é calculado pela direção diagonal e registro,independente da mão; não existe target fitting. O segmento mão→Q25 mostrado no diagnóstico é uma guia de dois stills,**não voo executável**. Um cartão separado remove corpo/cabeça apenas para inspecionar o plano distante e fica claramente marcado como diagnóstico.

Galerias carregam os oito PNGs em referências fortes,validam schema/tipos/SHA do fixture antes da leitura tipada,comparam metadados com idle normal atual e desenham em47. Cada direção captura seis cartões (normal,duas poses disponíveis,duas sem estoque,diagnóstico) no viewport1280×720; ampliações2x/4x são crops96×96 desse mesmo viewport,nearest,sem redesenhar ator em94/188. A ordem de comandos é realmente ordenada antes de desenhar.

78checagens de raster/topologia passaram e132checagens estáticas de schema/registro/dependências passaram. Há54pins na coorte fechada. Nenhum resultado de compilação,importação,engine ou aceitação óptica é alegado por esses números.

Preservados os rascunhos/recusas: os ids de view com underscore foram recusados antes de render; receitas sucessoras02 mudam só esses ids para hífen. NW02 tinha um resto do contorno antigo da mão nos rows48..49 abaixo da bolsa. NW03 altera só a máscara de remoção do braço antigo até row50; poses próprias,palmas,fonte da cabeça/pés,registro e rigs não mudam. A versão02 fica guardada,mas não é a fonte ativa NW. Não houve pintura local de PNG.

## Execução do coordenador

Somente projeto original `C:/Users/Sammy/Documents/ChatGPT/Lunavale Game`. O coordenador escolhe Godot e executa os comandos do handoff. Pastas fresh sugeridas:

- NE: `test-results/e1_seed_ne_stills_20261030/headless01/native` e `gpu01/native`.
- NW: `test-results/e1_seed_nw_stills_20261030/headless01/native` e `gpu01/native`.

Scripts: `res://tests/review_seed_northeast_stills01.gd` e `res://tests/review_seed_northwest_stills01.gd`.

Usar `--headless --path <original> --script <script> -- --evidence-root=res://<fresh>`; para GPU,remover `--headless` e adicionar `--capture` depois de `--`. A janela precisa manter foco. Falha de schema/pins produz `setup_abort01.json`; uma tentativa inválida não deve ser substituída nem promovida a gate.

Revisor independente: conferir braço/palma humanos e proporção em47,gesto junto à bolsa,mão aberta/direção3/4costas,ausência de antigo braço/mão,identidade literal,nenhum pixel de grão atravessando cabelo,disponível/stock0 e diagnóstico separado. Verificar as ampliações como crops literais. Não exigir artificialmente que grão oculto apareça. Somente após os dois stills de cada vista serem aprovados pode começar seu ciclo; não aprovar ciclos,Main,outras vistas,família,publicação ou E1 com este pacote.
