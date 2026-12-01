# Rega S/W — duas poses próprias por vista, fonte apenas

Lote de autoria manual no PixelLab Workbench, sem geração paga e sem pintura local. **Não há ciclo, integração ao Main, alteração de rega real ou publicação.** A revisão artística independente deverá abrir os originais nativos em 47px antes de liberar os ciclos.

## Fontes finais para o primeiro ensaio nativo

| Vista | Corpo/atlas/fixture | Idle corrente | Canvas / pivô / registro / densidade |
|---|---|---|---|
| Sul | `assets/art/action_v6/watering_south_pose01/rig_stills02/` | `motion_v3/hero/idle/down/00.png` | 64×64 / (32,60) / (0,0) / 56→47 |
| Oeste | `assets/art/action_v6/watering_west_pose01/rig_stills02/` | `motion_v3/hero/idle/left/00.png` | 64×64 / (32,60) / (0,0) / 56→47 |

Cada vista tem preparar e inclinar/regar, seis camadas corporais compartilhadas de 64×64 e duas projeções próprias do regador starter de 40×36. IDs de vista `s_*` e `w_*`, datasets distintos. Rotação zero: a projeção foi desenhada, não obtida girando ou espelhando E/N. A ferramenta é separada, rígida e substituível.

S tem corpo frontal e regador encurtado em perspectiva, com a rosa voltada para o observador. A mão direita anatômica aparece à esquerda da tela, na alça; a outra sustenta a lateral inferior. W usa o idleLeft original, mão direita no lado distante/superior da alça e mão esquerda visível sob o recipiente. O corpo E não foi espelhado. As camadas preservam literalmente cabeça/rosto, pés e os trechos centrais de roupa/alça; W preserva a bolsa lateral original. Os braços anteriores foram retirados das regiões substituídas.

O bico elevado é a âncora `equipment.working_edge`; o ponto de chão canônico Q25 é **outro ponto**. S: (32,89.7872340425532); W: (2.212765957446805,60). Não se ajustou o herói/ferramenta ao alvo. O fluxo de fonte usa a ligação bico→chão somente no still inclinado: S em frente e abaixo do corpo; W no plano distante, antes de corpo/cabeça/ferramenta. Colunas diagnósticas removem corpo e cabeça para mostrar as duas pegas; são identificadas e não representam o composto final.

## Procedência e revisões preservadas

- Regadores próprios: Workbench `44ba2801-1b19-4042-9de6-8690c61baf88`, duas projeções por direção, rampas próprias E/N.
- Corpo01: `c5627c8a-1175-4bc3-ba76-e3386d33c7a3`, retido por recorte de bolsa W amplo demais.
- Corpo02: `9049b3c2-2ae3-4dcc-ba76-b6022101fe4f`, reintroduz literalmente a bolsa W; fonte preservada.
- Corpo03 final: `4c3c70ac-e9a6-44fd-ab5e-5766a2b94a56`. O preview da ferramenta usa no próprio Workbench pixels literais do regador nativo01, evitando uma diferença de cinco pixels do rasterizador de primitivas entre canvases. Corpo/anatomia não mudaram nesta etapa.

`native_receipt01.json` e `native_receipt02.json` fixam URLs e hashes dos exports. `export_stills01.py` falhou deliberadamente ao detectar a divergência e deixou um `rig_stills01` parcial S, sem fixture: **não é fonte válida**. A recusa está em `export01_refusal.json`; nenhum arquivo histórico foi sobrescrito. `export_stills02.py` apenas concatena literalmente as matrizes NPZ nativas em PNG e escreve metadados. Não pinta, retoca ou reamostra arte do jogo.

`source_checks02.json`: 82 verificações literais; `preflight01.json`: 83 verificações estáticas adicionais e 24 composições aritméticas F32, sem engine. Erros máximos previstos das pegas: primária 0.8125px; secundária 0.813650px, com tolerância normal de 2px. Esses resultados **não são aceite óptico ou teste Main**.

## Galeria e execução pela coordenação

Harness: `tests/review_watering_south_west_stills01.gd`.

A galeria valida o esquema completo antes dos decoders normais, usa cache forte de texturas e compositor sem alterações. Verifica 2 vistas × 2 stills × 3 origens fracionárias × alturas47/56; origem/tamanho de todas as camadas seguem o idle corrente. Captura 1280×720 com 10 cartões: normal, preparar, inclinar/fluxo e dois diagnósticos por vista. Os crops 2×/4× são nearest do **47px capturado**, sem redesenhar a 94px. Não executa Main, não instala catálogo, não consome energia/água ou sementes e não usa save pessoal.

Após a importação normal dos PNGs novos, root executará o harness headless e GPU com `--capture`, cada um sob uma pasta nova `res://test-results/...`. Consulte `handoff01.json` para CLI e hashes. A coorte explícita pequena inclui os decoders/renderizador e dependências transitivas, idles e catálogos lidos, novas fontes e os arquivos normais protegidos. E/N, Main966, Game, renderer, manifesto e projeto permanecem literais.

Próximo gate: revisão independente dos **quatro stills nativos**. Só depois dela poderá começar a autoria dos ciclos S/W; materiais e Main seguem dependentes desses gates. Nada deste lote está publicado.
