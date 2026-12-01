# Reprodução headless da barra oeste e do dano recebido leste

A bancada abre a cena combinada 03 com o catálogo privado assinado. Depois do título e do prólogo, monta o piso de história 1 com a seed efetiva 82424. Usa as posições de referência do herói e dos slimes. A posição dos inimigos fica fixa para reproduzir a composição, e a preparação do slime leste começa com 145 ms restantes. O ataque segue pelo resolvedor nativo do inimigo, incluindo alcance, visada e defesa. Hotbar, direção e Espaço usam eventos de teclado pelo controlador real.

Uma cópia instrumentada lê a barra e o retângulo do texto onde o Main os envia ao desenho. A bancada confirma que o Godot sem janela chamou o desenho em cada passo. O oráculo de oclusão projeta o segmento entre a barra e a silhueta do dono na grade de parede. O oráculo do número compara a caixa de fonte com as caixas opacas do herói e da ferramenta e usa o HP medido antes e depois. Essas duas medidas são geométricas. Os quadros anteriores continuam sendo a referência dos pixels visíveis. [Diagnóstico original](../README.md)

| Caso | Reprodução | Controle da transação |
| --- | --- | --- |
| Oeste, slime 2 | A barra cruza a célula sólida (20, 19) nas três amostras. O segmento tem 13 pixels amostrados de parede. A pose está parada e mede uma distância menor que na captura móvel original. | O golpe da sequência 1 resolve o cobre `ore:1:1:false:13` na célula (18, 20). Herói conserva 160 HP. |
| Leste, slime 0 | O golpe nativo reduz o herói de 160 para 158 HP. O Main desenha `−8`. No impacto, a caixa do texto cruza aproximadamente 15 × 4,94 px da silhueta. A barra do slime fica junto ao piso e não cruza parede. | O golpe da sequência 2 resolve o cobre `ore:1:1:false:7` na célula (17, 4). O ataque inimigo tem ID e delta de HP próprios. |

Os dois golpes de mineração passaram pelo evento nativo uma vez cada. Ambos levaram o depósito de 2 a 0 HP, cobraram 4 de energia e entregaram um cobre e 8 XP. O laudo registra os retângulos, o transform do canvas, a marca e a invencibilidade nos passos 5, 9 e 15 a 60 Hz. O progresso isolado foi restaurado nos dois modos.

## Execução e reuso

Use uma cópia independente sob `test-results` com Godot de console e recursos já importados. O executor verifica os pinos, copia as fontes para o projeto privado e insere apenas a observação do desenho e do ataque. Ele aceita `--driver` e `--manifest` para o próximo conjunto que use a mesma interface de teste. Se o controlador mover a chamada de desenho da barra ou da cifra, adapte os pontos de observação para ler a saída que realmente chega à tela. As três condições do oráculo continuam as mesmas.

~~~powershell
$work = 'docs/evidence/e1_joint_tool_route_20261112/feedback_occlusion01/reproduction01'
python -B "$work/run_feedback_occlusion01.py" --project $copia --godot $godot --output feedback_known --expect-known
python -B "$work/run_feedback_occlusion01.py" --project $copia --godot $godot --output feedback_strict
~~~

A primeira execução sai com código 0 quando os três defeitos reaparecem. O campo interno `feedback_occlusion.passed` permanece falso. A execução estrita sai com código 1 nessa mesma fonte. Use a execução estrita para validar a correção futura. O ensaio focal não cobre todos os tamanhos, toque ou a revisão contínua do cartão.

[Recibo](receipt01.json) · [Relatórios dos dois modos](native01.zip)
