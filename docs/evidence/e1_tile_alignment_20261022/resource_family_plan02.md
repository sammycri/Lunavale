# BL-012.03 — família mineral por tiles: plano de autoria 02

22/10/2026. Proposta executável, somente leitura e especificação. Nenhuma imagem,
operação PixelLab, execução Godot, distribuição, save ou catálogo foi alterado por
este documento. O backlog único continua em `docs/21_backlog_producao.md`.

## Ponto de partida e dependência real

O piloto próprio `stone/1x1` corrigiu o apoio que antes ficava ao norte da célula.
O novo alvo expôs contatos corporais altos em S/SE/SW; não se deve elevar a pedra
ou voltar ao pivô antigo para escondê-los. A expansão de arte começa somente após
o gate da composição corrigida em Main. O perfil corporal completo candidato é
`assets/art/action_v6/mining_tile_contact01/profile_pending02.json`, SHA256
`a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241`.
Os aceites locais de corpos/rigs ou de starter/60 Hz não substituem a matriz que
a coordenação está executando. Este plano pode ser preparado em paralelo.

Fontes lidas: BL-012.03 e seus adendos; `docs/25_grade_e_interacao.md`; o dossiê
`docs/evidence/e1_tile_alignment_20261022/README.md`; `TileResourceGeometry`,
`WorldGrid`, `World`, `DungeonGenerator`, `DungeonPersistence` e migração de Game;
a receita/fonte do piloto; os pareceres da revisão mineral anterior e o estudo
local `e1_tile_reference_20261021/visual_construction.md`. A referência externa
orienta modularidade e separação entre desenho/base/altura/ordenação. Nenhum
pixel, paleta, motivo ou mapa de Stardew é insumo desta autoria.

### Marco próprio que deve ficar intacto

| Insumo | Valor observado |
| --- | --- |
| Fonte | `assets/art/tile_resources_v1/pilot_stone01/source.png` |
| SHA256 PNG | `293cdd956925e1c817d73275271c39cbe2c0ecf02ca01a5a78bd7dae336df300` |
| Canvas / alpha medido | 40×40 / `[4,8,35,36)`; alpha somente 0/255 |
| Padrão visual | Massa única angular baixa, planos superiores oblíquos, frente rasa, fraturas contidas; sem aro, botão ou pedestal |
| Registro | Apoio nativo `[20,26]`; sort `[20,30]`; impacto `[20,13]` |
| Altura desta pedra | `face_height_world=12`, valor desta fonte, não regra para todos os materiais |
| Variante | `pilot_stone01/variant_pending01.json`, SHA256 `f5c6e8e5a6af4f674d6d3eed4b3bb25afff701cb5e4fa667873919321111afad` |
| Receita | `recipe_authored.json`, SHA256 `d51109b1be33e3d13331342ee976f44e4696f68e823939917e6ed144a7dc7cf4` |
| Origem / custo | Workbench próprio `28c7e661-d583-438d-9570-25d1c36b3614`; 0 incluídas AI / US$0 |

O aceite visual anterior de cobre03b/ferro03b/cristal03b serve como estudo próprio
de material, não como autorização para deslocar/reusar suas antigas bases ou
recolocar uma fonte alta dentro da nova grade. Ferro em U/bacia, cristal como
pilares/tampa e faixa de cobre semelhante a líquido foram problemas documentados.

## Entrega visual completa

Os tipos efetivos são `stone`, `copper`, `iron` e `crystal`, conforme os catálogos.
Os footprints efetivos são 1×1, 2×1, 1×2 e 2×2. A família correspondente tem 16
combinações: conservar o piloto `stone/1x1` e autorar as outras 15 fontes. Essa
matriz deriva dos dados e tamanhos pedidos; não cria um novo limite de produto,
um segundo backlog, materiais fictícios ou uma quantidade arbitrária de retakes.
Variantes estéticas adicionais só terão lugar quando houver necessidade de mapa
e card correspondente. Tier da picareta não multiplica as fontes do minério.

| Material | 1×1 | 2×1 | 1×2 | 2×2 |
| --- | --- | --- | --- | --- |
| Pedra | Piloto existente, preservado | Laje oblíqua alongada, fratura deslocada e dois planos desiguais | Crista baixa que recua para o norte, frente curta e lados próprios | Matacão compacto assimétrico com três massas conectadas; nada de quatro pedrinhas |
| Cobre | Host baixo quebrado, inclusões angulares em veios curtos ramificados | Massa horizontal com veio que muda de plano e termina antes das bordas | Host em profundidade com ramificação entre patamares, sem virar coluna | Rocha larga de volumes desiguais e poucas inclusões bem distribuídas, sem faixa líquida contínua |
| Ferro | Massa densa e mais escura, planos quebrados com placas metálicas opacas embutidas | Laje pesada de placas inclinadas e frente irregular, sem aro/cavidade | Rocha em recuo com corte frontal baixo e veio que acompanha a perspectiva | Bloco rochoso quebrado com placas interrompidas; não cubo, bacia ou parede uniforme |
| Cristal | Host rochoso real e dois ou três prismas curtos de alturas diferentes enraizados nele | Base contínua baixa com grupos irregulares separados por rocha, sem repetir um prisma | Host em profundidade, terraço frontal e prismas menores no recuo | Massas rochosas conectadas e grupos de prismas de alturas/orientações próprias, sem pedestal dominante |

Todas as massas serão desenhadas em sua resolução nativa. A orientação 1×2 não
será uma rotação de 2×1: topo, fachada sul, lados, apoio e ordem dos planos precisam
manter a mesma câmera oblíqua. A maior não será resize, tiling, espelho ou colagem
da pequena. Reutilizar a linguagem de planos e as rampas próprias de pedra é
coerente; reutilizar a mesma silhueta sob quatro cores não entrega os materiais.

O cobre deve ter contrastes terrosos/cobre ferruginoso, sem brilho espalhado como
líquido. Ferro deve ler como metal pesado inserido em rocha, com poucas arestas
frias, não cromado. Cristal usa planos azulados/roxos e raízes visíveis em host;
pontas maiores precisam ter massa e apoio correspondentes. A luz segue o piloto;
nenhuma fonte ganha halo, borda luminosa, textura aleatória ou sombra-plataforma.
O reconhecimento em 1× sem rótulo é o gate, não uma contagem fixa de cores.

## Contrato espacial que cada receita deve cumprir

Manter célula de mundo 32×32, perfil `lv47-pixel-camera1` e densidade comum 47/56.
Canvas e tamanho lógico são distintos. Como ponto de partida de produção,
40×40, 80×40, 40×80 e 80×80 nativos fornecem retângulos raster de 34×34, 67×34,
34×67 e 67×67. São envelopes transparentes práticos, não caixas para preencher
nem obrigação de que todos tenham igual altura. Nenhum ajuste local de escala
será usado para encaixar uma receita que falhar.

Cada fonte recebe, a partir de seus pixels reais, seu próprio conjunto completo:

- `variant_id`, `kind`, `tile_size`, `profile_id`, caminho e SHA256 da fonte;
- `native_canvas`, `ground_anchor_native` e suporte nativo não degenerado;
- `face_polygon_native`, `face_height_world`, `sort_anchor_native` e impacto;
- `review_status=pending`, `fixture=false` e origem/receita/custo recuperáveis.

O centroide do suporte deve coincidir com o apoio nativo (tolerância atual
1e−4); é esse apoio que mapeia ao centro da reserva. O centro do canvas ou do
bbox não o substitui. Sort fica dentro do suporte e o impacto dentro da face.
A altura positiva será medida da relação entre a face desenhada e seu apoio:
a projeção da face pelo deslocamento `altura/raster_scale.y` deve caber no suporte.
Não impor 12 unidades ao ferro ou cristal só porque essa foi a altura da pedra.
Não deslocar face/impacto para pixels vazios para passar em uma prova analítica.

O alfa inteiro, inclusive sombra/franja se existir, deve caber na reserva depois
do único transform raster e de seus arredondamentos comuns. O compilador já
verifica as duas possibilidades de empate e a extensão opaca maior que um tile
no eixo declarado como 2. Uma arte estreita em canvas grande não vira 2×1/1×2.
Recorte, apoio, suporte, face, sort e efeito usam o mesmo mapeamento; nada ganha
offset separado na chamada de desenho. Pontos absolutos nativos não se misturam
com coordenadas relativas ao pivô. Revalidar o raster efetivo em origens positivas,
negativas e fracionárias antes da captura de contato.

`contact_native` do corpo é apresentação legada do decoder, não regra nova para
posicionar recursos. Dano segue a célula selecionada inteira, com um ocupante/ID.
O golpe precisa continuar visualmente convincente contra a superfície real nas
bordas acessíveis do objeto. Para massas grandes, conferir todas as células que
endereçam o mesmo objeto e os efeitos na face: um impacto autorado único não
justifica faísca flutuando longe do golpe. Se essa composição exigir evolução do
contrato de apresentação, registrar o defeito e resolver sua autoria/engenharia;
não compensar por snap do ator/alvo, ferramenta alongada ou fitting por frame.

## Produção determinística gratuita e rastreável

Proposta de destino novo: `assets/art/tile_resources_v1/family02/<kind>/<WxH>/take01/`.
O piloto atual continua sendo referenciado literalmente. Nenhum original,
perfil histórico ou catálogo normal será sobrescrito.

O artista especifica polígonos de massa/plano, fraturas, inclusões e cores em
receita Workbench própria. Partes úteis: host, planos frontais/superiores e
inclusões minerais, com raízes conectadas e sem pixels flutuantes. Estes grupos
ajudam a futura autoria de desgaste/quebra em BL-019; não significam que esses
estados ou drops físicos estejam sendo produzidos agora.

Por fonte, guardar antes de qualquer repetição: receita exata, recibo, ID retornado,
PNG nativo, SHA do arquivo e RGBA canônico, variante pendente e observações de
alpha/base/face. Comparativos 1× e ampliados devem usar os pixels literais; grade
de diagnóstico e imagem limpa ficam ambas disponíveis. Recuperar por ID após
queda de sessão, sem reenviar uma operação concluída. Alterações por defeito
concreto ganham nova revisão com patch/lista de pixels e fonte anterior preservada.

Orçamento desta proposta: **0 gerações incluídas AI / US$0**. Autoria por `draw`,
`edit` e montagem/inspeção exatas do Workbench, gratuitas, sem fallback pago. Um
novo ledger registra cada operação gratuita e a revisão de origem; não empresta
saldo dos antigos ledgers de kit, mineração ou personagens. Este documento não
enviou nenhuma dessas operações e não autoriza um job AI disfarçado de ferramenta
gratuita. Se surgir dependência fora desse caminho, a coordenação registra o
bloqueio e resolve o escopo antes de gasto ou substituição de origem.

## Geração, ocupação e persistência que ainda faltam

Estado lido: `DungeonGenerator.GENERATOR_VERSION=1`, save de Game versão4 e
`DungeonPersistence.schema_version=1`. O gerador emite `copper`, `iron`, `crystal`
em uma célula; `World` ainda constrói esses registros com `tile_size=ONE`, IDs
ordinais `ore:dia:piso:modo:índice` e HP existente. Pedra é um recurso real do
exterior, mas não é atualmente um kind de ore emitido/validado pelo gerador.
Logo, arte grande e fixtures não entregam automaticamente sua distribuição.

A integração deve produzir um descriptor explícito por entidade, com material,
origem top-left e footprint, centro derivado da reserva e identidade/HP únicos.
Reservar todas as células antes de aceitar outro mineral, inimigo ou baú; recusar
parede, água, borda, portal, escada, spawn, bases e o caminho obrigatório. Não
buscar uma posição alternativa com outro prêmio/ID para disfarçar uma colocação
inválida. Reconstrução do mesmo layout deve ser determinística, inclusive quando
um recurso já foi removido. Uma grande precisa ter aproximação realmente acessível
e não bloquear a rota de saída. Navegação já marca/libera todo o footprint; provar
que a nova geração usa esse caminho sem apagar terreno sólido.

No piso de prova, colocar pequenas e grandes com artes reais, depois exercitar
2×1 e 1×2 com o mesmo contrato. Definir as distribuições por material/piso/bioma
conforme progressão existente, sem transformar tamanho em um material novo ou
multiplicar HP/recompensa pelo número de células. Se a pedra grande passar a ser
gerada na mina, ampliar explicitamente os kinds e validadores correspondentes;
não apenas inserir um sprite numa lista que hoje só aceita três ores.

Mudança de footprint, ordenação ou distribuição altera o layout/digest e o
significado dos ordinais V1. É obrigatória versão nova de geração e uma migração
escrita antes da ativação. Recomendação executável: conservar a reconstrução V1
para instâncias visitadas e identificá-las pela versão/layout original, usando o
novo gerador para novas instâncias. A estrutura atual tem versão global e registros
estritos, portanto precisa de evolução explícita de schema/validação para essa
convivência; só aumentar uma constante faria o loader recuperar/descartar estado,
o que não preserva HP parcial/removidos. A alternativa de snapshots/mapeamento de
IDs também precisa prova exata; não se pode inferir que o mesmo ordinal agora
seja a mesma rocha. A coordenação escolhe e documenta os números de versão final
e a estratégia antes de mudar o gerador normal.

Provas de persistência: HP parcial da mesma entidade atingida por células diferentes;
remoção de todo footprint; save/load e reconstrução sem prêmio/XP duplicado;
instância antiga V1 com removidos e HP parcial; nova instância com tamanhos mistos;
dia/seed/modo/piso preservados; layout incompatível/futuro recusado sem destruir
arquivo; ator nunca carregado dentro de uma nova massa. Não criar uma segunda
fonte de HP, inventário ou recompensa dentro dos metadados gráficos.

## Ordem de execução e divisão sincronizada

1. **Coordenação / root:** fechar o gate da nova pedra contra a família corporal
   corrigida. Só então liberar a autoria do lote seguinte; plano não é publicação.
2. **Arte A:** autorar cobre/ferro/cristal 1×1 e seus metadados, preservando o piloto.
   **QA:** rever o conjunto sem rótulos em 1×, na mesma câmera/chão e ao lado do
   herói; comparar formas, câmera, apoio, altura e material com o antigo. Root
   integra opt-in e prova cada fonte por input/contato antes de expandi-la.
3. Com a linguagem pequena aceita, dividir autoria independente por família para
   evitar dois donos no mesmo caminho: **Arte A — stone/copper**, **Arte B —
   iron/crystal**, cada qual autorando 2×1/1×2/2×2 com receitas próprias. A ordem
   das formas dentro da família segue o primeiro gate de volume grande e seus
   defeitos, não um lote cego. QA confere fontes e geometrias antes de Main.
4. **Engenharia / root:** após essas fontes reais aceitas, reunir conjunto pendente,
   colocação/gerador/save versionados e piso de prova. Engenharia pode preparar
   o contrato de migração em paralelo, mas não ativar distribuição dependente de
   arte ausente. **QA independente:** auditar identidade/ocupação/persistência e
   ler as composições capturadas, sem alterar os insumos que está aprovando.
5. **Coordenação:** congelar a matriz suportada e publicar atomicamente somente
   depois de todos os gates. `publication_gate` já recusa variante ausente,
   fixture ou pendente; não preencher um slot faltante com resize/small fallback.

Os papéis são uma proposta para os quatro agentes disponíveis, não novos cartões.
Root mantém a sequência das dependências e os leases. Se Arte B estiver ocupada
com outro bloqueio, a mesma especificação é executável em sequência sem mudar o
padrão ou declarar um subconjunto como família completa.

## Critérios de conclusão do lote

- As 16 combinações possuem fontes próprias/versões e metadados válidos; o piloto
  preservado conta uma vez. Revisão visual reconhece os quatro materiais sem
  rótulos, coerentes em 1×, sem recolor de uma massa repetida ou ângulo diferente.
- Arte e geometria compilam no mesmo raster, sem halo fora da reserva, apoio
  deslocado, face em vazio, altura copiada sem motivo ou alfa pequeno disfarçado
  de objeto grande. Fixtures comprovam somente o contrato lógico.
- Main comprova aproximação real, célula correta, um contato/custo/efeito por
  gesto e um HP/ID por objeto; todas as células ocupadas endereçam a mesma entidade.
  Conferir oito headings, cancelamentos, 30/60/144 Hz, bordas/quinas/LOS, remoção,
  passagem posterior e planos opostos de oclusão onde a aproximação os alcança.
  Os quatro tiers conservam pegas/âncoras; transporte de um aceite exige comparar
  dependências exatas e declarar o que foi efetivamente recapturado.
- Leituras de sequências completas distinguem contato, assentamento e repouso;
  comparativos limpos/grade e floresta/mina não são substituídos por contagens ou
  mockups. Cobertura é declarada antes da captura, sem reduzir o gate após falha.
- Piso real e geração reservam tamanhos sem sobreposição/rota quebrada; versão e
  migração preservam progresso e transações. Não basta um atlas de tamanhos.

Isso entrega o padrão intacto e seus volumes/registro a BL-019. Desgaste, quebra,
drops físicos, kit da caverna e o aceite artístico humano de BL-022 continuam nos
cartões existentes, sem alegar que o feedback inteiro ou E1 se encerrou aqui.
