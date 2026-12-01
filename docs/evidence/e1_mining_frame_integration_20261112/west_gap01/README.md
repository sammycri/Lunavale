# Folga residual de contato a oeste

O candidato de oito vistas atingiu a reserva de cobre 2×2 `ore:1:1:false:1` no primeiro piso da Mina da Aurora, seed 82424. A reserva começa na célula (29, 11). O golpe selecionou (30, 11) a partir dos pés `(1010.901611328125, 357.125)`, alcançados por teclado. A prova usou o World normal, com a mesma arte assinada de cobre que validou o contato anterior.

Com a receita atual na execução, o golpe aplicou dano e consumiu 4 de energia nos quatro níveis, enquanto a marca ficou ausente. A preparação K2 e a tentativa de −1 px recusaram contato. O piloto em memória aplicou −2 px às duas partes da ferramenta e às palmas quando as duas tentativas anteriores falharam. O corpo e a célula permaneceram fixos. Os quatro níveis passaram a emitir uma marca no ponto `(987, 358.5)`, com a mesma transação. O nível inicial manteve 1 HP. Cobre, ferro e lunar quebraram a reserva, entregando +1 cobre e 8 XP.

O controle adjacente `(1010.625, 357.125)` e a posição histórica `(1010.901611328125, 367.106689453125)` mantiveram a correção de −1 px. O gesto livre em `(1012.125, 357.125)` selecionou (31, 11), manteve 2 HP e custo zero. Todas as dez sessões passaram por cancelamento pendente e por Continuar. Foram 20 gestos e 2.446 verificações, sem janela. [Recibo](native01/receipt01.json) · [Laudos e fontes originais](native01/native_west_gap01.zip)

O caso é uma prova local do deslocamento. A avaliação da pegada em movimento e a varredura nativa das outras posições continuam necessárias. A malha óptica anterior ainda registra 12 lacunas nas linhas 357,125, 359,125 e 371,125. [Malha assinada](../../e1_mining_joint_scene_20261112/all01/tiers01/pose_export01/samples/west01/report01.json)

## Reprodução

Use a árvore de fontes registrada no recibo, com o controlador combinado já materializado. O arquivo nativo guarda a cópia exata desse controlador e as variantes de teste. A execução gera somente nomes exclusivos na bancada e usa uma pasta de resultados nova.

```powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west_gap01'
python -B "$work/run_west_gap01.py" --godot $godot --output test-results/west_gap_starter_new --modes gap fixed adjacent archived --materials starter
python -B "$work/run_west_gap01.py" --godot $godot --output test-results/west_gap_upgrades_new --modes gap fixed --materials copper iron lunar
python -B "$work/archive_west_gap01.py" test-results/west_gap_starter_new test-results/west_gap_upgrades_new --archive test-results/west_gap_receipt_new
```
