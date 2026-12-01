# Ataque do protagonista · revisão 0.2

Criado com a ferramenta integrada ImageGen, usando `../npcs/hero_directions_v2.png` como referência de identidade. O PNG RGBA original foi copiado sem alterações; análise de alpha mediu 24 retângulos e âncoras. O catálogo é `scripts/hero_action_catalog.gd`. São seis poses em cada direção e a simulação aplica contato 0,12 s depois do início do golpe.

## Prompt final

Use case: stylized-concept. Create a production pixel art spritesheet for Lunavale Godot game. Reference image is HERO IDENTITY AND EXACT ART STYLE ONLY. Preserve this same brown-haired young adult adventurer, teal open jacket, cream shirt, brown trousers boots and satchel. Create 24 NEW sword attack animation poses: 4 rows, 6 evenly spaced cells each. Row1 facing south/front, Row2 north/back, Row3 west/left, Row4 east/right. Each row sequential windup -> raised sword -> forward slash -> followthrough -> recovery -> neutral ready pose. SHORT steel sword visible in hand, no glowing effects, no trails. Entire body and sword within each cell, generous transparent gutters 20 pixels, consistent body scale across ALL frames, constant feet baseline in each row, same ground anchor centered in each cell, no clipping. Crisp beautiful modern pixel art with clear small pixel clusters suitable for rendering height47px. Transparent RGBA background, no text labels grid or scene. Canvas1536x1024, each cell256x256. Identity and rendering must closely match reference, direction and motion must be clearly readable. At least6 distinct body poses each row; do not repeat walk frames.


## Enxada, picareta e regador

`hero_hoe_v2.png`, `hero_pickaxe_v2.png` e `hero_watering_v2.png` acrescentam 72 poses: seis por direção, quatro direções por ferramenta. Foram criadas com ImageGen integrado, preservando a identidade do mesmo protagonista. [tool_generation.json](tool_generation.json) registra os três prompts completos, referência e destinos. `build_tool_catalog.py` somente lê os PNGs e escreve metadados; componentes de gotas são incluídos no recorte sem alterar a âncora corporal. Não houve edição raster por Python.

O catálogo `scripts/hero_tool_catalog.gd` fornece ações de 0,42 segundo com contato aos 0,21 s, no quarto quadro. O render mantém proporção e pivô medido, sem esticar poses individuais.
