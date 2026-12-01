# BL-011.05 — recolhimento livre noroeste

O golpe livre conserva a retirada do quadro de impacto durante K3. Em K4, a única mão ativa gira a picareta rígida em torno da pega enquanto o tronco retorna ao registro original. A rotação absoluta muda 15,49° entre K3 e K4. A distância horizontal retorna de 5 para 0 px até 450 ms. Os dois últimos quadros de K4 usam exatamente o corpo original antes do repouso. Os pés e as sete linhas inferiores conservam seu registro. [Sobreposição anterior](../capture02/receipt01.json)

A matriz sem janela passou 38.352 verificações em 96 gestos reais nas pedras de cobre 1×1 e 2×2, nas faixas −7 e +7 e nos controles. Abrange inicial, cobre, ferro e lunar. Os 48 golpes livres tiveram 1.392 quadros examinados sem sobreposição visível de nenhuma parte da ferramenta sobre o minério. Os 48 acertos repetiram a seleção, o impacto, o dano, o custo, o material e a marca assinados. [Recibo nativo](native_northwest_recovery01.json)

A captura com a picareta inicial e a pedra 2×2 confirmou a correção em 99 quadros com foco. No gesto livre +7, K3 caiu de 15 para zero pixels de aço sobre o cobre, e K4 de 18 para zero. K0–K2 ficaram em zero. O livre −7 conservou zero em todo o ciclo, e o acerto −7 conservou o mesmo impacto, custo e marca. O ZIP integral da captura ficou em test-results/e1_northwest_recovery_gpu01/native_northwest_visual01.zip. As outras combinações têm prova sem janela. O piloto permanece privado. [Comparação](capture01/comparison01.json) · [Recibo da captura](capture01/receipt01.json) · [Prévia +7](capture01/free_plus7_2x.gif) · [Amostra assinada](capture01/original_samples01.zip)

## Reprodução

Execute na pasta original com o executável de console em $godot e uma saída nova.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/visual01/recovery01'
python -B "$work/prepare_recovery01.py"
python -B "$work/run_recovery01.py" --godot $godot --output test-results/e1_northwest_recovery_replay01
python -B "$work/prepare_recovery_visual01.py"
python -B "$work/run_recovery_visual01.py" --godot $godot --output test-results/e1_northwest_recovery_gpu_replay01 --material starter --size 2x2 --gpu
~~~
