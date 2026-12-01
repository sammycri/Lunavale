# Contato sudeste no cobre 1×1

Os cinco golpes que deixavam a picareta no vazio agora encostam nas duas artes de cobre e com os quatro níveis de ferramenta. O ajuste é escolhido ao iniciar um golpe admitido que ainda apresenta vão na pose original. Ele desloca a ferramenta rígida e as palmas juntas, preserva os pés e exige contato na célula selecionada.

Na faixa −7, a cabeça desce 1 px e vai 1 px à esquerda. Na faixa +7, sobe de 2 a 5 px conforme os pés. Os dois alcances maiores usam uma descida diagonal que contorna a silhueta do cobre antes da chegada. A correção fica integral entre 190 e 230 ms e se dissipa no recolhimento. A primeira trajetória deixava sobreposição antes do contato em três posições. A trajetória final eliminou essas sobreposições nos cinco golpes corrigidos. As outras poses e marcas foram iguais às do controle.

A varredura por teclado comparou 2.160 posições pareadas em 32 sessões. Nos 280 acertos 1×1 dos dois perfis, os 40 vãos fecharam. Nas duas rotas 2×2, a composição e o efeito permaneceram iguais ao controle. A arte 2×2 autoral ainda apresenta 56 acertos sem marca nessas rotas sudeste, somando 14 posições em cada nível. Essa medição amplia os casos identificados na matriz anterior e segue em BL-007.08.

As duas posições extremas repetiram o contato no relógio nativo, com a inicial e a lunar a 30, 60 e 144 Hz. O golpe afetou a mesma célula uma vez e cobrou 4 de energia. A escolha do ajuste agora segue a chave preparada quando a idade está a menos de um nanossegundo da fronteira. A [repetição focal a 144 Hz](key_locked_clock01.json) preservou o impacto na faixa +7. As capturas a 60 Hz preservaram 62 quadros focados. Na captura da inicial, o slime atinge o herói perto do impacto, com o efeito de dano visível.

[Prancha das duas faixas](native01/sudeste_duas_faixas_2x.png) · [Recibo](native01/receipt01.json) · [Relatórios e originais](native01/native_southeast01.zip)

## Reprodução

Na pasta principal, com o Godot de console em $godot, execute com saídas novas. Para a arte de controle, omita --authored e use fixture no nome da saída. Para o 2×2, use --size 2x2 e o sufixo _large. O arquivador lê as rodadas before01 e after02 e os oito replays focais de relógio.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01'
foreach ($art in 'fixture','authored') {
    $artFlags = @()
    if ($art -eq 'authored') { $artFlags = @('--authored') }
    foreach ($size in '1x1','2x2') {
        $name = $art
        if ($size -eq '2x2') { $name += '_large' }
        python -B "$work/run_se_follow01.py" --godot $godot --routes standard --size $size --baseline --output "test-results/e1_se_follow_${name}_before01" @artFlags
        python -B "$work/run_se_follow01.py" --godot $godot --routes standard --size $size --output "test-results/e1_se_follow_${name}_after02" @artFlags
    }
}
foreach ($rate in 30,144) {
    foreach ($stance in 'first','largest') {
        python -B "$work/run_se_follow01.py" --authored --godot $godot --routes standard --replay $stance --replay-rate $rate --materials starter lunar --output "test-results/e1_se_follow_clock_${rate}_${stance}01"
    }
}
python -B "$work/run_se_follow01.py" --authored --godot $godot --routes standard --replay largest --materials starter --gpu --output test-results/e1_se_follow_visual_largest01
python -B "$work/run_se_follow01.py" --authored --godot $godot --routes standard --replay first --materials lunar --gpu --output test-results/e1_se_follow_visual_first01
python -B "$work/archive_se_follow01.py" test-results test-results/e1_se_follow_archive_new
~~~
