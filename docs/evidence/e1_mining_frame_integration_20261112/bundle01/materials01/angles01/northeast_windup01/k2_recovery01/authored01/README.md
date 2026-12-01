# Recortes autorais de impacto e recolhimento nordeste

Os 25 recortes recompõem os braços com peças rígidas da arte original. As mãos, os punhos e o antebraço mantêm seus pixels. A junção da manga foi redesenhada na paleta do personagem. Os pixels visíveis da cabeça, o quadril e as botas foram conferidos contra a origem em cada recorte. A [prancha a 1x](atlas_1x.png) mostra todas as variações.

A [captura do pior ferro](../graphics_authored01/README.md) confirmou a leitura do braço e da perna traseira no impacto e no recolhimento. A matriz repetiu os 72 impactos nos quatro níveis, preservando a célula, o pivô, o ângulo, a ponta, a marca e a contagem de pixels visíveis da cabeça da picareta. Os 384 corredores, 384 gestos livres e quatro controles de cobre nordeste 2×2 permanecem idênticos. A picareta inicial a 60 Hz e a lunar a 144 Hz completaram a transação no ferro e retornaram ao repouso.

O [patch substitutivo](ne_k2_authored_replace01.patch) aplica sobre o [piloto K2/K3](../README.md). Ele troca apenas o caminho e os pinos do atlas no helper e no gerador. O patch passa `git apply --check --whitespace=error` sobre a fonte candidata. Instale `impact_recovery_authored.png` e `impact_recovery_authored.png.import` em `assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/` na cópia candidata. A instalação compara o PNG e os pixels RGBA. A revisão em janela cobriu o pior ferro. Os demais recortes foram inspecionados a 1x e medidos no Godot sem janela.

- [Atlas autoral](impact_recovery_authored.png), [importação](impact_recovery_authored.png.import) e [pinos e pegas](atlas_receipt01.json)
- [Recibo por posição](receipt01.json) e [prova nativa](native01.zip), 341325 bytes, SHA-256 `24be26f063e48a14b3afb0fd511c0ac9a0fc4c7ac0bca52bdc0a2cf7283cf49d`

