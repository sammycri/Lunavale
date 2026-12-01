# Ensaio transacional das 84 suítes com a vara

O ensaio usa o Main `6ce34156` e o perfil 02 que passaram no [Main real](normal_rehearsal_review02.json). A [ponte das 84 suítes](regression84_plan01.md) mantém as 80 primeiras definições originais e adapta apenas a referência ao Main nas quatro últimas. O teste de câmera e toque continua entre as 80.

Da pasta do projeto, verifique a identidade dos insumos e as 27 saídas fixas sem iniciar o Godot.

```powershell
python -B ./docs/evidence/e1_rod_normal_support_20261111/rehearse_rod84_02.py --check-only
```

Para executar, aponte para o console local do Godot e use uma pasta de evidência nova.

```powershell
python -B ./docs/evidence/e1_rod_normal_support_20261111/rehearse_rod84_02.py --godot $GodotConsole --output res://test-results/e1_rod_normal_support_20261111/release84_rehearsal01
```

O script confere o estado inicial, guarda os bytes do Main e de `project.godot` fora do repositório, ativa temporariamente o Main candidato e o ponteiro da vara, roda a importação e executa o [worker 02](run_legacy84_candidate02.py). A saída contém `import.log`, `worker.log`, `suites/report01.json` e `transaction_receipt01.json`. Para aceitar o ensaio, o recibo deve registrar `passed`, `restored` e `fixed_reports_restored` verdadeiros. O prazo vale para cada suíte e deixa o worker concluir sua própria restauração. A execução também restaura o Main, o ponteiro e a configuração se uma etapa falhar.

Se houver desligamento ou encerramento forçado, confira primeiro que o worker e o Godot que ele iniciou já saíram. Com a mesma pasta de evidência, use `--recover-from` em vez de `--godot` e `--output`. A recuperação confere o diário e os hashes das cópias, preserva alterações concorrentes inesperadas e verifica o estado das 27 saídas fixas. Se o próprio worker foi interrompido e uma saída fixa divergir, confira o diário e a cópia da suíte correspondente antes de restaurá-la. Qualquer versão concorrente de `project.godot` fica preservada em cópia privada com o caminho no recibo.

O preflight retornou 84 suítes, 80 herdadas, quatro adaptadas e 27 saídas fixas. Uma simulação em pasta temporária conferiu restauração da configuração byte a byte, do Main ausente ou já candidato e do ponteiro parcialmente escrito. Também confirmou que alterações inesperadas do Main e do ponteiro ficam preservadas e são reportadas, com a restauração da configuração ainda tentada. A execução nativa completa gera seu próprio recibo na pasta do ensaio.

A execução nativa passou nas 84 suítes e restaurou Main, ponteiro, configuração e as 27 saídas protegidas. A [auditoria independente](rod84_independent_review01.json) conferiu cada suíte e os quatro relatórios nativos finais. O [índice](rod84_receipts01.json) e o [arquivo de evidências](rod84_receipts01.zip) conservam o recibo, os logs e o preflight com a vara ativa.

## Reexecução com espada e rede

1. Monte o próximo Main sobre o que estiver instalado e confira o patch e sua inversa contra esses bytes. Se espada e rede estiverem prontas para aprovação na mesma publicação, ensaie as duas com a vara no mesmo Main e com os três perfis escolhidos.
2. Gere uma ponte sucessora a partir do inventário congelado e das quatro closures originais. Preserve ordem, fontes, modos e as 27 saídas das 80 primeiras execuções. Nas quatro seguintes, confira a inversa byte a byte e mude somente a referência do freeze e o SHA ativo do Main dentro dele. Preserve o campo histórico `new_Main`, o gate Water e a expectativa original de todos os demais valores dos relatórios. O [gerador inicial](prepare_regression84_bridge01.py) chama `v9.plan()`, que exige o Main original `03559686`. Após a primeira publicação, use as definições congeladas do v7 e as closures originais já verificadas pela [ponte inicial](regression84_bridge01.json) como insumo do sucessor.
3. Registre o estado inicial de cada ponteiro no novo ensaio e fixe as fontes, os leitores e as evidências das famílias incluídas. Se a vara já estiver publicada, recupere o ponteiro existente byte a byte no fim. Use a bateria anterior integral como regressão e acrescente as suítes nativas da espada e da rede. Confira no mesmo Main as trocas de equipamento, as transições, o intervalo entre ações, o cancelamento, recompensas sem duplicação, controles de mouse e toque e carregamento de salvamentos existentes.
