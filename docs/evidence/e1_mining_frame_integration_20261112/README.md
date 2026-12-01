# Família de picaretas no controlador base

O seletor de ensaio usa quatro direções, quatro níveis e os ramos livre e admitido. A bancada instancia a cena normal, anexa uma cópia do próprio Main com a integração e conserva o World original. Os ativos de pose e as máscaras de impacto são lidos do [perfil assinado](../e1_mining_joint_scene_20261112/all01/tiers01/pose_export02/README.md). O seletor normal continua apontando para a família publicada. O leitor exige aprovação e as oito direções quando usado na validação de publicação.

A [projeção por direção](../e1_mining_cell_selector_20261112/README.md) alimenta o retículo e a célula capturada no início do gesto. O contato volta a consultar a ocupação e a linha de visão da célula congelada. A sonda altera a posição bruta da mira durante o gesto e verifica que o alvo original continua sendo resolvido. Desenho e ordenação consomem os comandos preparados do quadro capturado. O efeito usa a mesma pose, o metal assinado e a geometria do minério antes de alterar o HP.

As duas ordens passaram em 64 gestos a 60 Hz, 32 acertos, 24 quebras e 6.412 verificações. As quatro direções passaram no cobre 1×1 e 2×2 nos quatro níveis. O teste nativo capturou o golpe por Espaço, pausou um novo gesto antes do contato, usou Menu principal e voltou por Continuar nas oito sessões. O save preservou o HP, a remoção, a mochila e o XP, e o gesto cancelado ficou sem custo ou efeito. Os valores numéricos foram comparados após a leitura do arquivo de progresso.

A captura em janela com a lunar conferiu 248 quadros das quatro direções e os mesmos resultados da sessão sem janela. Nas quatro quebras, a pedra já sumiu no primeiro quadro de impacto. O ponto do efeito foi calculado sobre o contorno anterior à quebra. [Prancha](native01/quatro_vistas_lunar_2x.png) · [Recibo](native01/receipt01.json) · [Originais](native01/native_frame_main01.zip)

A prova usa o cobre assinado e o primeiro piso gerado em progresso isolado. A publicação requer ampliar a prova de BL-007.08 para as posições intermediárias e o kit mineral, preparar o seletor normal e validar o lote completo.

A [captura com o aviso reposicionado e as barras](feedback01/README.md) repetiu o percurso lunar no mesmo Main base. As oito ações e o retorno por Continuar foram iguais aos do controle.

O [controle no jogo instalado](native01/control_v3_01.json) confirmou a família v3 ativa com 2.532 verificações, oito casos e 704 quadros lógicos. O percurso cobriu norte e sudoeste, inicial e lunar, com restauração do progresso isolado. [Relatório integral](native01/control_v3_01.zip)

O [ensaio do leste](east01/README.md) acrescentou as três faixas aos quatro ciclos estáticos. As duas ordens passaram em 80 gestos, e as três faixas passaram em janela com a lunar. O [oeste](west01/README.md) acrescentou 16 gestos e repetiu o ponto original da folga nos quatro níveis. O [noroeste](northwest01/README.md) repetiu os contatos com inclinação e cabeça girada nos dois tamanhos, com 124 quadros lunares em janela.

O [ensaio conjunto](combined01/README.md) incorporou o nordeste e executou 128 gestos, com 64 acertos e oito retomadas por Continuar. O ponto de efeito agora usa a chave de impacto mesmo quando uma atualização lenta termina na recolha. As 620 imagens em janela cobrem a lunar nas oito direções e o nordeste inicial e lunar na posição onde a reserva fica à frente dos pés. A prova combina os mesmos quadros com os avisos e as barras reposicionados.

## Reprodução

Na pasta principal, importe as cinco novas texturas com o Godot. O ponteiro normal deve corresponder ao controle assinado.

~~~powershell
& $godot --headless --path . --editor --import
$work = 'docs/evidence/e1_mining_frame_integration_20261112'
python -B "$work/run_frame_main01.py" --godot $godot --output test-results/e1_frame_main_new
python -B "$work/run_frame_main01.py" --godot $godot --output test-results/e1_frame_visual_new --materials lunar --routes standard --gpu
python -B "$work/archive_frame_main01.py" test-results/e1_frame_main_new test-results/e1_frame_visual_new test-results/e1_frame_archive_new
~~~
