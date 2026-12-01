# Nove pilotos de identidade — cobre, ferro e lunar em E/S/N

Autoria de receitas nativas somente, 23/10/2026. Dependência satisfeita no escopo visual: master starter conjunto02, SHA `caa70897bcfac9c7dba6c3dfbf6e26fdd1f08a9de96a2da0ff0a5073fa644325`, autoriza derivação de tiers; não aprova estes desenhos novos, rig, contato oculto, matrizes ou publicação. Fontes e contratos vêm do inventário02 SHA `220d0fc1089f61acce51647fb6194f382044ebcb70dc61d2605cecbbfb353649`, sem reabrir os oito starters.

## Escopo e execução proposta

Três jobs gratuitos de desenho nativo, zero geração AI: `east01`, `south01`, `north01`. Cada job contém três views locais, `copper`, `iron`, `lunar`, e cinco slots por view. E/S mantêm canvas40×56; N mantém48×64. As views têm offset0,0 e saídas próprias; não são imagens esticadas nem transformações de um bitmap. O transporte nativo usa100/40/40/220/80ms; gameplay475ms e contato140ms emE/N,190ms emS permanecem metadados imutáveis fora destes jobs.

E/S têm quatro desenhos nas cinco chaves; N também conserva a sequência literal `raised/advance/contact/contact/withdraw`. A arte de ferramenta K2/K3 se repete apenas porque a receita aprovada e as pegas/projeção coincidem. O corpo continua com seu assentamento próprio. Nenhum fixture, clip, corpo, pointer, reader ou perfil quatro-tiers é escrito por esta autoria.

## Construção dos materiais

As operações vetoriais próprias aprovadas de cada pose preservam madeira e contorno. Novas operações nativas desenham peças e faces **dentro** da superfície metálica existente. Cada tier recebe a sua rampa de metal e uma cor adicional controlada para o hardware. Madeira e tinta de contorno continuam com os valores starter.

| Tier | Desenho interno além da paleta | Câmera e leitura |
|---|---|---|
| copper | Faceta quente assimétrica e rebite pequeno em encaixe forjado; luz pontual e sombra de assentamento em posições diferentes | EmE o rebite ocupa a face lateral oblíqua, emS a frente mais larga, emN só a pequena face exposta; não se inventa uma placa frontal quando a câmera vê o lado |
| iron | Colar reforçado de arestas retas, com bevel em dois planos e canto escuro de união | A faixa fica oblíqua/trapezoidal conforme a pose, sem engrossar cabo, esconder a entrada da madeira ou alargar a cabeça |
| lunar | Canal angular curto e detalhe de meia-lua no encaixe, com turquesa contido no metal | Nas faces estreitas N basta uma ou duas marcas direcionais; nenhum símbolo completo forçado, aura ou brilho sobre mãos |

O hardware é específico por direção/pose. Não se aplica um carimbo 2D igual a todos os quadros, flip, fit por bbox ou recolor de PNG. A base geométrica nativa é reutilizada porque o contrato exige o mesmo volume; os novos padrões de forja/colar/canal têm coordenadas e topologia próprias, distintas entre os tiers. Se parecerem apenas tintas diferentes ou ruído no tamanho real, os pilotos serão retidos.

## Guardas de fonte e pós-render

- Preservar alpha de todos os pixels, contorno tinta, toda madeira, P/S e seus vizinhos, working-edge e seu entorno. Peças internas só podem atuar em pixels metálicos visíveis da fonte própria. As máscaras e listas de coordenadas são metadados/inspeção; nenhum raster é pintado localmente.
- Cada chave registra o fixture, frame corporal, tool transform, sockets, rect, pegas, aresta, scale_height e segmentos literais. N continua **sem** segmentos; sua P23,58/S25,52 não vira P14,32/S14,24.
- A receita base não muda coordenadas, espessura de traço, shape, caminho da madeira ou contorno. As únicas substituições de seus comandos são nomes de cores metálicas para a paleta do tier. Hardware separado acrescenta um mapa autoral de pixels nativos dentro das ROIs metálicas verificadas.
- Preflight prova pins, formatos, cláusulas de comando e coordenadas de hardware sobre metal permitido. Não promete que a saída do serviço reproduziu o bitmap fonte; essa comparação precisa acontecer nos downloads originais.
- Depois do render, conferir por view/chave: NPZ recompõe PNG; canvas/slots/padding, alpha, contorno e madeira exatos; cinco crops/arestas/pegas/segmentos; cores limitadas à paleta do respectivo tier; nenhum hardware nas zonas protegidas ou componente solto. Ler material/encaixe em1×/47px, sequência, comparação E/S/N e troca de tier. Guardas não substituem parecer artístico independente.

Este lote são nove pilotos e45 slots, não24 vistas adicionais aceitas,32 combinações prontas ou perfil completo. A root revisará os JSONs antes de qualquer chamada; custo realizado nesta preparação: zero operações nativas, zero AI, zero USD. Não há serviço, motor ou PNG local nesta tarefa.
