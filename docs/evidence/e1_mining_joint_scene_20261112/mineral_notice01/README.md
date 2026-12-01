# Aviso de minério fora da silhueta do personagem

A [captura anterior](../south_tiers_graphics01.png) mostrou o aviso da recompensa sobre o torso na quebra ao sul. A produção coloca o texto 42 px acima do centro da pedra e o desenha no primeiro plano. O número de dano da espada já usa `CombatFeedbackLayout` para consultar os limites opacos da arte e encontrar espaço livre. O registro de insetos usa um aviso da HUD. A candidata reaproveita o posicionador da espada para manter o texto localizado no mundo.

O aviso conserva conteúdo, cor e duração. Quando a trajetória original cruza a silhueta prevista da animação, a emissão escolhe uma faixa lateral junto ao personagem. Cada quadro passa novamente pelo posicionador, que protege os limites opacos atuais do corpo e da ferramenta, a marca de contato, a área segura, a HUD e os controles de toque ativos. A faixa permaneceu estável nas coordenadas do mundo durante o assentamento da câmera nas rotas medidas. A candidata roda em um controlador privado. Sua composição encaminha as partículas de minério após o desenho herdado e restaura o vetor original antes de sair. Uma eventual integração pode encaminhar a partícula de mineração no próprio desenho da produção.

## Resultado headless

Cobre 2×2 ao sul, faixa −4 px, picaretas de cobre, ferro e lunar a 60 Hz. Os nove gestos reproduziram os mesmos resultados da captura anterior. Nos seis golpes que quebram a pedra, o aviso durou 71 amostras e expirou. Nos três gestos livres, nenhum aviso surgiu.

| Medida | Resultado |
| --- | ---: |
| Verificações | 3.660 |
| Caixas antigas que cruzavam o corpo ou a ferramenta | 426 de 426 |
| Caixas propostas que cruzaram corpo, ferramenta, marca, HUD ou controles | 0 de 426 |
| Avisos desenquadrados no viewport da bancada | 0 |

A comparação com os nove laudos da captura anterior encontrou igualdade literal nos campos de cada caso, incluindo seleção, HP, energia, XP, minério e efeito de contato. A leitura mede caixas opacas da arte e caixas tipográficas no viewport. A captura gráfica, as telas estreitas, a sobreposição de avisos simultâneos e as trocas de ferramenta durante a duração do texto seguem pendentes. [Recibo](native_notice01.json) · [Relatórios originais e registros do motor](native_notice01.zip)

## Reprodução

Com as dependências assinadas da bancada sul no local, execute os comandos na raiz do projeto. Use um diretório novo por nível. A preparação confere o Main atual, a matriz de origem, o posicionador e a candidata.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/mineral_notice01'
python -B "$work/prepare_notice01.py"
$env:LUNAVALE_MINING_SHARED_VIEW = 'down'
$env:LUNAVALE_MINING_SHARED_SIZE = '2x2'
$env:LUNAVALE_SOUTH_LANE = '-4'
foreach ($tier in 'copper','iron','lunar') {
    $env:LUNAVALE_SOUTH_TIER = $tier
    python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_notice01.gd --mode headless --timeout 180 --output "res://test-results/e1_notice_replay_${tier}" -- --only-60
}
python -B "$work/archive_notice01.py" --output-prefix test-results/e1_notice_replay_receipt test-results/e1_notice_replay_copper test-results/e1_notice_replay_iron test-results/e1_notice_replay_lunar
~~~

Para a próxima conferência visual, use uma pasta nova e `--mode gpu` com `LUNAVALE_MINING_SW_FULL_CYCLE=1`. A captura anterior recortou o centro. Use o PNG 960×540 ou um recorte horizontal mais largo para avaliar a posição lateral do texto.

## Captura e comparação

~~~powershell
python -B "$work/run_notice_visual01.py" --prepare-only
python -B "$work/run_notice_visual01.py" --godot $godot --output test-results/e1_mining_notice_visual01
~~~

A opção `--tier all` repete para cobre, ferro e lunar. A opção `--archive-only` relê uma captura em `--output` e gera outro conjunto de laudos com `--archive <pasta-nova>`. A validação usa a mesma fonte assinada e confere os 93 hashes por nível. Para cada golpe que quebra a pedra, compara nos quadros 12 e 20 a presença da cor de glifo (219,195,154) na faixa exclusiva nova e sua retirada da faixa exclusiva anterior. O ZIP guarda originais e controles, e a prancha inclui o texto lateral.

## Medição futura de bordas e toque

O mesmo `review_main_mining_notice01.gd` serve como controlador nas duas exposições. O procedimento de controle e entrada é o da [bancada de espada](../../../../tests/test_combat_feedback_layout02_edge_touch04.gd), aplicado só na bancada de teste.

1. Antes do gesto, configure `touch_controls.configure({"mode":"on","safe_insets":Vector4(42,28,36,24)})`, chame `main._sync_safe_ui()` e confira em `touch_controls.snapshot()` que o controle está habilitado. Leia as caixas efetivas da HUD e transforme a caixa de `control_rect("use_tool")` com `get_global_transform_with_canvas()`.
2. Para a exposição por toque, aproxime-se pela rota sul e dispare o golpe com `InputEventScreenTouch` de pressão e soltura no centro de `Usar`, em coordenadas de viewport. Verifique um único gesto, consumo e recompensa, controles sem donos após soltar e uma caixa de aviso integralmente dentro de `row.safe`. Compare a caixa com todas as caixas bloqueadas e exija uma posição na qual a faixa preferida cruzaria um controle real para comprovar o desvio.
3. Para a exposição de borda, reproduza a mesma rota por teclado com o toque desligado e os mesmos insets. Use um deslocamento explícito da câmera da bancada para que `row.preferred` ultrapasse a borda lateral ou superior por pelo menos 1 px sem mover pés ou minério. Conte os quadros em que `row.safe.encloses(row.placed)` e confirme que o aviso continua visível e afastado da silhueta. Registre separadamente o ajuste de câmera, a ausência de sobreposição e os hashes. Repita no viewport lógico de 960×540 e num de 640×360 antes de concluir cobertura de telas estreitas.

Os dois ensaios são critérios de continuação. A prova arquivada cobre a faixa sul central a 960×540, com teclado.
