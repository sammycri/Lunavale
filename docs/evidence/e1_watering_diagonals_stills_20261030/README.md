# Rega diagonal — oito stills starter próprios

Entrega de autoria manual gratuita no Workbench: **preparar e verter nas quatro diagonais**. Não há ciclo, outros materiais, Main, evento de rega real, alteração de Core/Game/normal ou publicação. O lote S/W4 permanece congelado e literalmente verificado.

## Identidade e geometria

Cada corpo vem do próprio idle atual — `up_right`, `up_left`, `down_right`, `down_left` — com cabeça/rosto, pés e regiões originais de roupa/alça/bolsa preservadas. Todas as quatro vistas usam canvas64×64, pivô32,60 e registro real0,0; o registro0,2 exclusivo de Up não foi copiado. A densidade permanece56→47. Não há espelho automático de E/N/S/W ou de outra diagonal.

Os oito regadores são projeções3/4 próprias, separadas e rígidas em canvas40×36/atlas80×36. Usam o desenho cilíndrico, alça arqueada, bico com rosa e a rampa starter da família própria já aceita. Cada projeção tem duas pegas opacas e conectadas e bico elevado; não se usa ícone nem rotação/esticamento para fabricar o ângulo. NE/SE carregam com a mão direita anatômica próxima; NW/SW carregam com a direita distante, com a mão próxima dando apoio. A ordem dos seis layers preserva essas oclusões.

NE/NW mantêm ferramenta/fluxo no plano distante, com corpo/cabeça ocluindo naturalmente. SE/SW usam plano frontal. O Q25 é calculado exclusivamente da direção e dos pés; o bico elevado permanece independente. Os stills vertendo ilustram a ligação visual bico→chão, sem evento ou fase de gameplay. Os cartões técnicos retiram corpo/cabeça/braços e mostram apenas duas palmas + regador: **não são o composto final**.

## Fontes finais e histórico preservado

- Tool final04: Workbench `d35590c0-5d5f-4afe-bb97-cd79802d91a6`, exports em `watering_diagonals_pose01/{ne,nw,se,sw}/tool04/`.
- Corpo final03: Workbench `d47ec43b-57f4-4e68-8c51-2b28f5f54007`, exports em `.../stills03/`.
- Runtime de revisão: seis atlas corporais por vista em `.../rig_stills02/`; ferramentas usam seus `tool04/full.png` nativos. Perfil conjunto `.../profile_stills02.json` contém quatro directions, quatro datasets e oito IDs de projeção prefixados `ne_`, `nw_`, `se_`, `sw_`.

As fontes iniciais permanecem guardadas. Tool01/02 recusaram margem SE; a causa foi medida no NPZ, sem desligar o guard. Tool03 tinha um ponto de pega NW isolado;04 usa um ponto real da alça e move somente a mão respectiva, preservando a posição do regador. Corpo02 refinou o contorno da roupa exposta ao remover braços antigos;03 acompanha a pega corrigida. Não houve geração paga ou pintura raster local.

O export01 comparava também RGB invisível sob alpha0 dos idles diagonais (`1,3,7,0`) contra o zero transparente exportado pelo Workbench, deixando um NE `rig_stills01` parcial. O export02 exige igualdade de **todo alfa dos pés e de todos os seus pixels RGBA visíveis**, além da cabeça opaca e do conteúdo original de bolsa/roupa. Nenhuma diferença visível foi dispensada. A recusa e o motivo estão em `export_refusal01.json`. `export_stills02.py` somente concatena literalmente arrays NPZ nativos em PNG, sem retocar ou reamostrar arte.

## Validação e limite do gate

`source_checks02.json`:152 verificações literais, zero falhas. `preflight01.json`:182 verificações de autor, zero falhas;48 composições F32 (4direções×2poses×3origens×2alturas), pegas máximas0.899762/0.971476px dentro da tolerância normal2px. Isso não é revisão independente, parser Godot ou aceite artístico.

`review_watering_diagonals_stills01.gd` reaproveita o schema completo da galeria já validada e valida tudo antes dos decoders. Cache forte de texturas e compositor normal sem alterações; fluxo respeita a ordem física da vista. GPU1280×960: oito compostos em47px, quatro repousos normais e oito diagnósticos separados; crops literais2×/4× do47px capturado, sem redesenhar em94px. Foco, drawvalid, fontes antes/depois e origens fracionárias são registrados.

Root executará check-only, importação dos28 PNGs de runtime novos e headless/GPU, usando as pastas/CLI novas do `handoff01.json`. Outro revisor deverá abrir todos os oito stills reais e verificar projeções, anatomia, pegas e oclusão norte. **Ciclos e materiais diagonais dependem desse aceite.** Não se publica nada deste lote.
