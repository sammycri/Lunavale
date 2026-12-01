# Varredura do recorte sul no cobre autoral 2×2

A bancada usou a revisão `b786fb1d`, os quatro níveis e a reserva `ore:1:1:false:13` do primeiro piso gerado pela semente 82424. As teclas de movimento e Espaço produziram cada amostra. No mesmo gesto capturado, a bancada comparou a composição original e a escolhida pelo recorte. Cancelar após a leitura preservou pés, HP e energia. Os resultados abaixo se repetiram nos quatro níveis.

| Faixa de entrada | Posições por nível | Golpes admitidos | Vãos originais | Fechados pelo recorte | Vãos restantes |
| --- | ---: | ---: | ---: | ---: | ---: |
| Esquerda | 361 | 57 | 21 | 6 | 15 |
| Direita | 342 | 54 | 40 | 32 | 8 |
| Total | 703 | 111 | 61 | 38 | 23 |

O recorte fechou 152 dos 244 vãos originais considerando os quatro níveis. Dos 444 golpes admitidos, 92 ainda têm vão no impacto. Nenhum ponto que já encostava perdeu o contato. Houve 874 comparações por nível em quadros que mudaram durante a preparação. A bancada amostrou 60 Hz e cada milissegundo de 164 a 189 ms. Nenhuma comparação mostrou a ferramenta encostando na silhueta visível antes de 190 ms, inclusive por aresta ou vértice.

## Posições que falhavam antes da extensão

Na célula (17, 20), os 15 casos ocorreram com pés entre x553 e x558, em y629,8662, y631,7328 ou y633,5995. Em (553; 629,8662), o vão de 5 px separa o aço em (556, 643) da borda em (561, 647). A pose precisa alcançar para a direita e para baixo nessa faixa.

Na célula (18, 20), os oito casos ocorreram com pés entre x594 e x598, em y629,8662 ou y631,7328. Em (598; 629,8662), o vão de 7,616 px separa o aço em (598, 644) da borda em (594, 652). A pose precisa de mais alcance para a esquerda e para baixo.

Nos 23 casos, aplicar o recorte (−3, +4) no quadro de impacto sem exigir a aprovação da receita ainda deixou o aço separado. O ponto projetado continuou na célula selecionada. Um único recorte horizontal atende parte de cada faixa. Os dois extremos exigem alcances em sentidos horizontais opostos.

A bancada alcançou 37 das 44 faixas escolhidas. Sete pontos de partida estavam bloqueados pelo cenário. Os resultados abrangem as duas faces acessíveis dessa reserva a partir do norte, com preparação em CPU e progresso isolado. A forma da pegada em movimento e o novo alcance nos extremos precisam de validação própria. [Posições, pinos e números completos](receipt01.json)

## Reprodução

Com o pacote sul e os [pinos históricos](../authored/sources01.json) em uma cópia isolada do projeto, use o Godot de console. O runner gera um teste apenas nessa cópia. O laudo integral foi guardado em `test-results/e1_south_scan_b786_raw01.zip`.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/south01/continuous01'
$runs = "$project/test-results/e1_south_scan_repro"
python -B "$work/run_south_scan01.py" --godot $godot --project $project --output $runs
python -B "$work/archive_south_scan01.py" $runs --output test-results/receipt_south_scan_repro.json --archive test-results/e1_south_scan_repro_raw.zip
~~~

## Repetição com as duas extensões

A candidata integrada fechou todos os 244 vãos originais nos quatro níveis. Dos 444 golpes admitidos nas 2.812 posições, todos confirmaram contato. Os 200 acertos que já encostavam mantiveram a marca original. As duas extensões responderam por 92 reparos além dos 152 do recorte inicial. Nas 5.708 comparações da preparação que mudaram de pose, nenhum pixel visível da ferramenta encostou na pedra antes dos 190 ms.

A faixa iniciada à esquerda inclui seis admissões na célula direita por deslocamento na colisão. O ensaio preserva a célula capturada por input. As 37 faixas caminháveis e as sete partidas bloqueadas se repetiram. Esta prova usa uma reserva autoral no primeiro piso e lê a pose antes de cancelar cada tentativa. As [transações da esquerda](left02/native01/receipt01.json) e [da direita](right02/native01/receipt01.json) confirmam HP, energia, recompensa e retomada nos extremos. [Recibo da varredura](live02/native02/receipt01.json) · [Relatórios originais](live02/native02/native_south_scan02.zip)
