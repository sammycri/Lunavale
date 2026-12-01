# Direção de arte — Lunavale

**Direção candidata BL-010, piloto com parecer independente favorável em 20/10/2026; encerramento pela coordenação.** O [backlog único](21_backlog_producao.md), especialmente BL-010 a BL-014 e BL-025, exige oito direções, validação de câmera/densidade e substituição de artes incompatíveis antes da expansão. O [piloto integrado](23_direcao_e_piloto.md) registra fontes, custos, critérios, triagem e evidências. O relato de falta de unidade visual permanece aberto; esta página não aprova o kit atual. E0 foi liberado pela coordenação; a família completa BL-012 espera direção e geometria BL-013.

## Referências verificadas

Foram inspecionadas visualmente as capturas reais do projeto do usuário: `Miaupocalipse/art/generated/whisker_farm/overview_v02.png` e `Miaupocalipse/art/generated/seven_tails_grove/gameplay_detail_v02.png`. Também foram lidos seus manifests de produção. A referência é uma pixel art detalhada, com volumes arredondados, contornos escuros quentes, vegetação em verde oliva/esmeralda e materiais reconhecíveis. Os cenários usam props raster independentes, não uma pintura única do mapa.

O acervo contém PNGs de alta resolução que simulam clusters, ao lado de sprites nativos pequenos. A referência também mistura casas diagonais e frontais; essa incompatibilidade não será copiada. Inspeção desta revisão incluiu as duas capturas e house, oak, ruins_arch e well locais. O piloto propõe raster nativo de densidade compartilhada, filtro nearest e canvas/pivô preservados. Bbox serve para medir ou recortar atlas declarado; não controla escala por frame.

## Identidade original

Lunavale contrasta a vida rural quente com uma tecnologia ancestral orgânica. Madeira de mel, telhas de terracota, terra ocre e verdes acolhedores dominam a vila. Lagos e cavernas introduzem azul-petróleo, ametista e cristais ciano. A Raiz-Mãe une raízes e circuitos com luz discreta. Nada de estética zumbi, logotipos de Miaupocalipse ou reprodução dos personagens de Stardew Valley.

Paleta orientadora: noite `#172b38`, sombra `#294a42`, folha `#547a45`, luz de folha `#9db968`, terra `#aa784b`, telha `#b4674a`, madeira `#d6ad69`, papel `#f0dfb4`, lago `#397d91`, cristal `#78d7d5`. A água e os sinais de perigo precisam ser distinguíveis por forma, movimento e ícone além da cor.

## Mundo e leitura

- Projeção ortográfica superior oblíqua baixa, vista do sul: fachadas/fundações/beirais horizontais, paredes verticais e topo de telhado/mesa visível. Sem planta rotacionada isométrica ou duas faces diagonais de casa junto de uma fachada frontal. O ângulo é validado na cena; não fixar graus arbitrários.
- Grade lógica32 para gameplay; tiles de arte podem ter outra dimensão. Contato só nas bases; copa/telhado dão volume e oclusão. Arco tem pilares separados e vão navegável; água tem margem que corresponde ao chão físico.
- Densidade candidata: corpo nativo56 =47 unidades lógicas; escala global47/56 para TODOS os novos assets, sem reescala por quadro. Casa/oficina192→161,14 lógicos; árvore128→107,43; arco128→107,43; tile32→26,86. Fonte integral e pivô mantidos. BL-013 valida pixel grid/movimento em resoluções reais antes de congelar.
- Porta útil mínima: largura28 e altura60 pixels nativos (23,5×50,36 lógicos); metadado `[x,y,width,height]` para corpo herói47 e contato18×10. Medir o retorno; corrigir porta baixa antes de replicar a família. Tamanho do canvas não é tamanho útil do objeto.
- Luz superior esquerda, sombras de volume à direita, contornos escuros quentes/verde profundo, clusters claros2–5px. Chão de baixo contraste; detalhes seletivos, sem ruído universal, blur ou sombras conflitantes.
- Grama e terra são materiais repetíveis de baixo contraste; caminhos guiam a pontos identificáveis. Bordas de água bloqueiam movimento, ponte é corredor navegável e profundidade é explícita.
- Casa da família: horta pequena, computador antigo reconhecível no interior, caixa de venda e poço. Praça: encontros, placa e comércio. Floresta: troncos, ruínas, clareiras e lago. Minas: silhuetas duras e minérios saturados sobre piso escuro.
- O cenário anuncia interações com sinal discreto; uma textura bonita não substitui o objeto funcional, a colisão ou a recompensa.

## Personagens, interface e animação

Humanos originais têm identidade própria: protagonista com casaco verde-azulado, cabelo escuro e bolsa; moradores com silhueta e ocupação visíveis. O acervo de Miaupocalipse tem personagens felinos e não atende a esse elenco humano. O primeiro atlas de Lunavale continha seis poses do protagonista, Rony, Clóvis, quatro arquétipos de moradores e quatro criaturas. Na segunda produção, os moradores passaram a ter 24 desenhos individuais, registrados em `08_elenco_visual.md`, com folhas próprias de animação e recortes medidos por transparência em `scripts/npc_visual_catalog.gd`. O atlas inicial é uma fonte histórica e referência, não o catálogo final do elenco.

Alvo: oito direções reais, idle neutro, caminhada com apoio/passagem/apoio oposto e emenda, corrida coerente e dash reconhecível pelo corpo. O BL-025 registra a cobertura atual e as famílias que ainda precisam das oito vistas. Não corrigir volume por reescala a cada quadro. Ferramenta separada do corpo; variantes da mesma família usam gesto/empunhadura/contato comuns. Golpe, despejar, lançar/recolher e varrer rede exigem movimentos adequados. Pilotos de dois ângulos difíceis antes do lote. A dívida visual de alcance da enxada não é resolvida pelo cenário. Inimigos distinguem preparação, ataque e recuperação; efeitos não escondem leitura. Pesca é boia/fisgada; rede sem minigame.

Interface: cartões de pergaminho claro ou azul profundo, bordas finas, tipografia legível em português, ícones acompanhados de nome. Contraste do texto acima do detalhe decorativo. HUD deixa livre o centro e apresenta vida, energia, hora e item equipado.

Alvos confirmados: desktop/Web/Android/iOS no primeiro lançamento. Revisar legibilidade em paisagem960×540, reservar margens de safe area e zonas de controle sem cobrir alvo/porta/boia. A bancada pode mostrar reservas visuais, mas isso não prova toque ou dispositivo real. Solo agora; co-op/romance em expansão. O teste de amostragem deve considerar que escala47/56 é racional e pode produzir shimmer; BL-013 compara contra eventual base1:1 sem ajuste por objeto.

## Produção e honestidade de estado

O primeiro acervo veio do projeto do usuário, com origem em `assets/art/PROVENANCE.md` e `assets/art/manifest.json`. Esta revisão inicia conceitos pequenos no PixelLab por preferência explícita do usuário. Teto inicial60 ampliado pela coordenação para90 gerações incluídas. Saldo977→898:79 consumidas, US$0 e nenhuma compra; bônus diário não se soma ao saldo de assinatura. Pedidos, respostas e seleção ficam em `assets/art/pilot_v1/`. A amostra inclui casa/oficina frontais, árvore ornamental, arco, Wang32 e poço operável. Fontes originais e derivadas têm receitas e hashes: geometria nativa da porta, paleta da árvore, alpha do arco e reflexos frios da água foram ajustados no PixelArtWorkbench gratuito. Não houve pintura por Python nem escala individual. As composições de cor do piso e o efeito de inspeção não substituem sprites.

A casa selecionada tem vão33×70 e a oficina32×66, medidos na fonte. A árvore corrigida é ornamental de vila; a tentativa de copa madura foi rejeitada e não aprova o Bosque. O chão usa grama com alpha0,20–0,35 sobre a cor-base medida para reduzir repetição, mantendo caminhos opacos. Estes assets são uma amostra de direção, não o kit regional completo. A integração deve ser revisada em captura real do Godot, com personagem em escala, colisão, oclusão, caminhos e UI. Aprovação artística do usuário e testes em cada plataforma continuam sendo etapas distintas da validação técnica local.


