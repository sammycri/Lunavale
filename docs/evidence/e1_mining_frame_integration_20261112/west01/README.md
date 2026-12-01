# Oeste no controlador base

No oeste, a pose de contato acompanha a grade de pixels. Quando um golpe já admitido ainda deixa uma folga na superfície do cobre 2×2, o leitor testa um deslocamento de 1 px na picareta e na mão que a segura. O ajuste só fica ativo quando fecha a folga observada. A célula e a posição do herói continuam as do golpe original.

O leitor conferiu 186 posições e aplicou o ajuste em 46. As quatro repetições do ponto de folga original passaram, uma por nível de picareta. A bancada também conferiu 20 quadros de base e 180 idas e voltas da preparação da pose. O arquivo inclui os bytes do leitor histórico `cec60336` e do teste conjunto `e5b30c30`, ambos conferidos com os hashes da execução. O leitor foi ampliado para o noroeste depois dessas provas. [Recibo](native01/receipt01.json)

| Ensaio a 60 Hz | Sessões | Gestos | Acertos | Quebras | Verificações |
| --- | ---: | ---: | ---: | ---: | ---: |
| Oeste com cinco vistas já integradas, duas ordens e quatro picaretas | 8 | 96 | 48 | 36 | 9.452 |
| Posição original da folga no oeste, com cobre 2×2 | 4 | 8 | 4 | 3 | 942 |
| Captura lunar da posição original | 1 | 2 | 1 | 1 | 365 |

Na posição original, o personagem chegou por entrada real ao contato da célula (30, 11). Os quatro golpes marcaram o impacto em (987, 361,5) e consumiram 4 de energia. A picareta inicial deixou 1 HP. Cobre, ferro e lunar quebraram o depósito e entregaram +1 cobre e 8 XP. As 12 sessões headless passaram pelo cancelamento pendente e por Continuar, preservando o estado do piso.

Os 62 PNGs da captura lunar passaram na verificação de foco, resolução 960×540 e SHA-256. A marca aparece apenas no acerto, do quadro 9 ao 18. O ZIP guarda dez originais que cobrem as cinco poses de cada ciclo, todos os relatórios e seus logs. A prancha vem da bancada do gesto, antes da integração do feedback. A posição do aviso visível na prancha pertence a essa versão da bancada. [Prancha](native01/oeste_lunar_ciclo_2x.png) · [Arquivo verificável](native01/native_west01.zip)

A família continua no seletor privado de ensaio.

## Reprodução

Com o console do Godot em `$godot`, execute a partir da raiz e use pastas de saída novas.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west01'
python -B "$work/run_frame_west01.py" --godot $godot --output test-results/e1_frame_west_joint_replay01
$env:LUNAVALE_WEST_REPLAY = '1'
python -B "$work/run_frame_west01.py" --godot $godot --output test-results/e1_frame_west_stance_replay01 --direction left --routes alternate
python -B "$work/run_frame_west01.py" --godot $godot --output test-results/e1_frame_west_visual_replay01 --direction left --routes alternate --materials lunar --gpu
Remove-Item Env:LUNAVALE_WEST_REPLAY
python -B "$work/run_west_reader01.py" --godot $godot --output res://test-results/e1_frame_west_reader_replay01
python -B "$work/archive_west01.py" test-results test-results/e1_frame_west_archive_recheck01 --historical-archive "$work/native01/native_west01.zip"
~~~

O arquivador usa os resultados históricos `e1_frame_west_joint01`, `e1_frame_west_archive01`, `e1_frame_west_visual01` e `e1_frame_west_reader01`. O parâmetro `--historical-archive` fornece a cópia do leitor usada por esses resultados quando o leitor da árvore já está em outra revisão.
