# Picaretas leste em quatro materiais

A [auditoria dos atlas](east_tier_geometry01.json) lê os quatro PNGs publicados e confere seus hashes, os cinco quadros, os recortes, a escala, os dois pontos de pega, a âncora e a partição de desenho. Os atlas têm cores próprias e o mesmo alfa. Cada paleta recompõe exatamente os 71 texels de aço no K2. Nas 597 posições nativas já arquivadas da picareta inicial, a projeção do aço visível coincide nas quatro artes. A origem dos pés, o avanço das palmas e a seleção de célula usam o perfil do piloto leste. [Auditoria reproduzível](audit_east_tier_geometry01.py)

O [controlador privado](review_main_mining_east_tiers01.gd.txt) usa o equipamento que a ação capturou no perfil normal. O corpo, a pose, o alcance, a mira e o relógio são compartilhados. As quatro fontes entram por seus metadados. O K0–K3 preserva as duas pegas quando estão ativas e o K4 retorna com a mão secundária solta, como no perfil original. A rampa mantém a mudança adicional em até 1 px por eixo a cada quadro de 30, 60 e 144 Hz. Esta prova de código e geometria complementa os 62 quadros gráficos já arquivados para a picareta inicial. A leitura visual dos outros três materiais segue pendente.

## Matriz headless

O [teste assinado](east_tier_native_sources01.json) usa o Main normal `74167b3a` e a cena normal já publicados com a navegação da mina, acrescentando apenas o controlador privado na sessão de teste. As três posições são golpe livre junto à emenda, acerto no primeiro ponto escolhido e golpe após caminhar até a colisão. O cobre 1×1 e 2×2 continuam no chão original da primeira mina. Cada sessão abre um save isolado. Os tiers sobem pela transação de compra do jogo. Os fundos dessa compra vêm de um recibo sintético do próprio teste.

O teste exige o atlas capturado em todos os cinco quadros, a origem dos pés imóvel durante o gesto, a transição e o impacto de uma única vez. Um acerto cobra quatro de energia e altera o HP em `1 + tier`. O HP inicial é dois. A picareta inicial leva dois golpes e as três melhorias levam um. A remoção libera as células e credita cobre e XP uma vez. O golpe posterior no vazio não muda inventário ou energia. Junto à colisão a 60 Hz, a interface Salvar e Continuar preserva material, piso, posição, remoção e recompensa.

1. Execute `python -B docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/build_east_tier_native01.py`.
2. Materialize os dois `.gd.txt` conforme o manifesto, com os nomes `.gd` em `tests/`. Mantenha os ensaios K2 e de rampa já materializados conforme os respectivos manifestos.
3. Execute `run_east_tier_matrix01.py --godot <console> --output res://test-results/<nova-raiz>`. A matriz roda os oito pares de material e tamanho em sessões sem janela, sem importação nem exportação.
4. Execute `archive_east_tier_matrix01.py test-results/<nova-raiz>` e acrescente cada `--failure-run` histórico da bancada que desejar anexar ao recibo.

Nas tentativas diagnósticas, o primeiro freeze carregava o hash do marco anterior à navegação publicada. A segunda execução encontrou um array sem tipo de taxas na montagem da bancada. A terceira exigia a posição da mão secundária durante o K4, quando a mão já está solta. Os ajustes ficaram na bancada. A execução focal corrigida passou os três casos iniciais 1×1 a 60 Hz, inclusive o Continue, em 1.018 verificações.

Os oito pares passaram no Godot a 30, 60 e 144 Hz. Foram 72 casos, 16.364 verificações, 132 gestos, 60 contatos com um efeito, 48 depleções e oito leituras por Continuar. A auditoria dos relatórios conferiu o caminho do atlas em todos os cinco quadros de cada gesto e os hashes dos oito saves. Os dois tamanhos usam a mesma seleção e o mesmo movimento para os quatro níveis. A sessão é privada e a matriz é sem janela. [Recibo nativo](native_east_tier_matrix01.json) · [Relatórios, saves isolados e diagnósticos](native_east_tier_matrix01.zip)
