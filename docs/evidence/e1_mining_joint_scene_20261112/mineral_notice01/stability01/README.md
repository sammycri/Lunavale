# Continuidade do aviso de minério

A [prova anterior](../edge_touch01/README.md) manteve o aviso inteiro em todos os quadros, mas encontrou um salto de 71,25 px na borda regular e uma relocação inicial de 387,83 px no tamanho compacto. A versão privada `stable02` guarda a posição inicial. Na borda, projeta o aviso abaixo da união dos quadros do gesto, do repouso e da marca de contato. Quando não há faixa de mundo a até 96 px da preferência, apresenta o texto num cartão de HUD na área segura. Fora da borda, o aviso sobe com a partícula enquanto o passo seguinte cabe. O reposicionamento do mesmo aviso, se necessário, fica limitado a 16 px antes de recorrer à HUD. O cartão usa o mesmo texto, tamanho de fonte, cor e relógio da recompensa.

Dois avisos iguais que precisam do mesmo espaço de HUD compartilham o cartão e recebem uma contagem de ocorrências. Cada recompensa continua a ter seu identificador e seu prazo. Quando a primeira expira, a segunda permanece no mesmo cartão. Para textos diferentes sem caixa disponível, a candidata reserva a duração em fila até existir uma posição segura. O cartão considera também o aviso de história ativo, que pode ter sido movido para fora da camada principal da HUD.

## Resultado nativo

Godot 4.7.2 headless a 60 Hz. A matriz repetiu 12 gestos com cobre 2×2 ao sul na faixa −4 px, nas duas resoluções com margens assimétricas. Os oito golpes que quebram o cobre produziram 568 quadros lógicos de aviso. A comparação com o controle preservou literalmente os resultados de seleção, energia, HP, minério, XP e efeito.

| Exposição | Posição usada | Maior passo por quadro |
| --- | --- | ---: |
| Borda 960×540 | Mundo, faixa inferior fixa | 0 px |
| Usar 960×540 | Mundo, fora do botão | 0,367 px |
| Borda 640×360 | HUD, caixa fixa | 0 px |
| Usar 640×360 | Mundo, fora do botão | 0,367 px |

As duas provas de sequência conservaram o golpe inicial por Espaço ou toque real. Enquanto o aviso estava ativo, a bancada chamou a transação nativa para outro depósito do mesmo piso gerado. O segundo depósito entregou imediatamente um cobre e oito XP, consumindo quatro de energia. Os avisos coexistiram por 53 quadros em cada exposição. Em seguida, o segundo ficou sozinho por 19 quadros sem trocar de posição. No tamanho regular, uma caixa estava no mundo e outra na HUD. No compacto, o cartão apresentou o contador ×2 até o primeiro expirar. A contraprova da primeira candidata, arquivada no mesmo ZIP, mostra que o segundo aviso compacto ficava sem caixa quando os dois textos eram dispostos separadamente.

A validação concluiu 9.580 verificações. A conferência gráfica de borda confirmou os dois tamanhos e o cartão na emissão. O ensaio headless da fila também passou para textos diferentes. A bancada esgotou cobre por entrada real e chamou a transação nativa da pedra em uma ocorrência declarada de teste, pois o piso assinado só gera cobre. A pedra entrou imediatamente no inventário e o texto ficou 53 quadros na fila sem perder duração. Quando o cartão do cobre expirou, o texto da pedra ocupou a HUD por 72 quadros. Mudanças de tamanho durante um aviso e a captura da fila em janela seguem pendentes. [Laudo da fila](native_notice_queue01.json) [Captura gráfica](visual01/README.md) O piloto permanece privado. [Recibo nativo](native_notice_stable02.json) · [Relatórios e contraprova](native_notice_stable02.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/mineral_notice01/stability01'
python -B "$work/run_notice_stable02.py" --godot $godot --output test-results/e1_notice_stable_replay01 --jobs 2
python -B "$work/run_notice_sequence02.py" --godot $godot --output test-results/e1_notice_sequence_replay01 --jobs 2
python -B "$work/archive_notice_stable02.py" test-results/e1_notice_stable_replay01 test-results/e1_notice_sequence_replay01 --output-prefix test-results/e1_notice_stable_replay01/receipt
~~~

Os executores conferem as fontes da bancada anterior, montam as fontes privadas com os hashes arquivados e aceitam `--resume` após bloqueio por captura concorrente. O arquivo original inclui a execução reprovada com `--counterexample test-results/e1_notice_sequence_matrix01/compact_edge`.

Para repetir a fila, execute `python -B "$work/prepare_notice_queue01.py"` após montar a candidata. Use os seletores `LUNAVALE_MINING_SHARED_VIEW=down`, `LUNAVALE_MINING_SHARED_SIZE=2x2`, `LUNAVALE_SOUTH_TIER=copper`, `LUNAVALE_SOUTH_LANE=-4`, `LUNAVALE_NOTICE_EXPOSURE=edge` e `LUNAVALE_NOTICE_VIEWPORT=compact`. Rode o executor privado com `--script res://tests/test_mining_notice_queue01.gd --mode headless --timeout 120 --output res://test-results/<pasta-nova> -- --only-60`. [Originais da fila](native_notice_queue01.zip)
