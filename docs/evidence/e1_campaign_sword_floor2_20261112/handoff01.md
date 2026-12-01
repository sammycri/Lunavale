# Ensaio de espada por input real no piso 2

A [cópia privada do Save5](resume_fixture01.json) conserva o dia 3, seed 81427, capítulo 5, equipamento inicial e o registro do piso 2 da campanha derrotada. O primeiro slime continua removido. A bancada grava uma cópia com o ponto de retorno na entrada gerada desse piso e entra pelo botão Continuar. O estado de derrota original mantém a volta à fazenda. A posição exata dos dois atores durante o desalinhamento antigo não ficou registrada.

O percurso usa as teclas reais para selecionar a espada, caminhar, orientar o herói e atacar. A navegação em passos de 8 px evita os gatilhos de transição. Ela procura uma posição caminhável onde a forma assinada da lâmina possa alcançar o corpo do slime. Perto dele, a bancada tenta uma sequência curta de desvio e último passo de orientação, revalidando a posição real antes de apertar Espaço. O resolvedor ainda usa os pés do alvo no instante nativo de contato. IA, HP, custo, cápsula, recuo e recompensa usam o controlador de referência.

O relatório guarda inputs e posições de cada movimento registrado, geometria e linha de visão antes do gesto e no contato, HP dos inimigos, energia, resultado da luta e recibos. O aceite exige derrotar as duas identidades geradas restantes em até 12 gastos, com até dois golpes sem candidato, dois recibos novos e os deltas nativos de cobre, ouro e XP.

## Executar

Copiar `tests/test_campaign_sword_floor2_input01.gd.txt` para `tests/test_campaign_sword_floor2_input01.gd` preservando os bytes. SHA-256 `e27532168c98b8acf72ed4040df825cd04a7852cb30895ffb89da9b1a9146324`. A bancada usa `tests/sword_private_regression_fixture01.gd` e a candidata exata `8df40020` do diagnóstico. O Main normal fica em `514a4e22`.

```powershell
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_campaign_sword_floor2_input01.gd --output res://test-results/e1_campaign_sword_floor2_input01/headless --mode headless --timeout 180
python tools/run_scoped_candidate.py --godot $godot --script res://tests/test_campaign_sword_floor2_input01.gd --output res://test-results/e1_campaign_sword_floor2_input01/gpu --mode gpu --timeout 180
```

A GPU prevê quatro capturas nativas, da retomada, da primeira aproximação resolvida antes e depois do contato e do piso limpo. O ensaio focal verifica se a estratégia chega à lâmina no piso real e libera a adaptação da campanha. A leitura por um jogador e o restante da campanha continuam como provas próprias.

A [captura no Godot](gpu_review01.json) repetiu o combate, com 496 verificações e quatro originais. O resultado manteve quatro golpes, quatro contatos, dois slimes derrotados e a vida inicial de 67,6.
