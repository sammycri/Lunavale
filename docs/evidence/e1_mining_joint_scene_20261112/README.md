# Contato no percurso sul, sudeste e sudoeste

Dois percursos começaram em histórias isoladas. Cada um percorreu o mesmo mapa da mina com as três direções no mesmo controlador. As ordens foram sudeste → sul → sudoeste e sudoeste → sudeste → sul. Os 12 golpes por input incluíram seis acertos com marca, seis gestos livres sem custo e duas quebras com recompensa. [Resultado e contraprovas](receipt01.json) · [Relatórios nativos](native_southern_joint01.zip)

O primeiro percurso encontrou um vão no sudoeste junto à colisão. O segundo encontrou um vão de 1 px no sul depois de mudar de lado na mina. Os pés e a célula foram mantidos. A mão e a picareta descem mais 1 px em cada uma dessas vistas quando a célula já admite o golpe. O sul já usava 1 px de descida na bancada anterior. O gesto livre conserva a pose original.

A [matriz sul no controlador conjunto](tier_receipt01.json) repetiu 216 gestos em três faixas, dois tamanhos, quatro níveis e três frequências. O teste gráfico a 60 Hz cobriu a faixa −4 px do cobre 2×2 com as picaretas de cobre, ferro e lunar. Verificamos 279 imagens dos nove gestos. No quadro de impacto após a quebra, o texto da recompensa atravessa o personagem e ainda prejudica a leitura do final. [Prancha](south_tiers_graphics01.png) · [Captura e amostra de originais](south_tiers_graphics01.json)

A descida do sul ainda precisa de uma pose intermediária. A revisão das oito direções no mesmo controlador continua em aberto. O ensaio usou fontes de revisão e progresso temporário.

## Reprodução

Na raiz do projeto, execute `python -B docs/evidence/e1_mining_joint_scene_20261112/run_southern_joint01.py --godot $godot --output res://test-results/e1_southern_joint_novo`. Repita com `--alternate` e um diretório novo para a ordem inversa. A matriz sul usa o [executor dos quatro níveis](../e1_mining_s_contact_20261112/tiers01/README.md) com `--joint`.
