# Sprites originais do elenco

Os arquivos `*_directions_v2.png` são folhas individuais: quatro direções, seis poses por direção, fundo transparente. Os arquivos `village_*`, `stone`, `lake`, `marsh` e `grove` preservam os primeiros estudos de identidade com quatro NPCs por folha.

- Metadados consumidos pelo jogo: `scripts/npc_visual_catalog.gd`.
- Coordenadas auditáveis: `frame_rects.json`.
- Reprodução dos metadados: `python assets/art/npcs/build_catalog.py` (Pillow, NumPy e SciPy). O script somente lê imagens e escreve metadados; não modifica PNGs.
- Prompts exatos e origem: `generation_manifest.json`, `directional_generation_manifest.json` e manifesto complementar do elenco.
- Direção visual e limites de acabamento: `docs/08_elenco_visual.md`.

O fundo contém RGB oculto sob alpha zero. Preserve o canal alpha; não use a cor RGB dos cantos como chroma key.
