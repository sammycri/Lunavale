# Percurso de mineração em oito direções com W03

A bancada copiou o Main combinado de oito vistas e carregou a família privada com a manga corrigida de oeste. O personagem entrou no piso 1 gerado pela semente 82424, selecionou a picareta inicial com a tecla 4 e percorreu faixas a 0, −7 e +7 px da linha de aproximação. Cada posição veio das teclas de movimento e foi avaliada com Espaço, a célula admitida pelo jogo e a posição real dos pés. Em cada amostra, o teste cancelou o gesto antes da transação. Cinco repetições independentes deixaram o gesto chegar ao impacto.

| Cobre | Posições | Livres | Admitidas | Vãos no contato |
|---|---:|---:|---:|---:|
| 1×1 | 748 | 485 | 263 | 25 |
| 2×2 | 743 | 313 | 430 | 7 |

O 1×1 percorreu as oito vistas no mesmo Main. No 2×2, o percurso longo visitou leste, sudeste, sul, sudoeste e oeste. A tentativa de chegar ao noroeste depois dessas rotas foi interrompida. As quatro sessões focais de sudoeste, noroeste, norte e nordeste reiniciaram o mesmo piso privado, com Main e World preservados dentro de cada execução. A faixa sul −7 do 2×2 tinha posição de partida bloqueada, e as outras duas cobriram os gestos livres e admitidos. O [recibo](native_receipt01.json) registra as células, trajetórias, pinos e tentativas de cada vista. O [arquivo bruto](native_w03_raw01.zip) preserva as execuções parciais e focais.

## Danos confirmados com vão

Cada repetição abaixo reduziu o HP do depósito de 2 para 1, debitou 4 de energia e executou o contato lógico uma vez. O observador recusou a marca porque o aço visível e a silhueta do minério não se tocaram. As distâncias usam a separação entre os pixels quadrados mais próximos no instante programado de contato.

| Direção | Cobre | Depósito | Célula | Pés (x, y) | Faixa | Vão |
|---|---|---|---|---|---:|---:|
| SE | 1×1 | 9 | (9, 20) | (289.018005, 631.118469) | −7 | 1,414 px |
| SW | 2×2 | 1 | (30, 11) | (992.301941, 341.798584) | +7 | 1 px |
| NW | 2×2 | 1 | (29, 12) | (945.293884, 421.698303) | −7 | 1 px |
| N | 2×2 | 1 | (29, 12) | (937.948730, 448.734680) | −7 | 2,828 px |
| NE | 2×2 | 7 | (17, 3) | (533.854919, 111.344589) | −7 | 2 px |

O registro também guarda a sobreposição visível da ferramenta inteira com a silhueta da reserva antes do contato, ou durante o gesto livre. Ela apareceu em 76 gestos admitidos e 32 livres no 1×1, e em 133 admitidos no 2×2. São pontos para conferir na janela porque incluem o cabo e a projeção da ferramenta erguida. A prova headless resolve as poses a 60 Hz e no instante exato do contato usando os mesmos comandos da cena. A leitura em movimento ainda depende de captura gráfica.

O caso inicial para corrigir é o sudeste 1×1. Cinco dos 35 acertos nessa reserva ficaram com vão, enquanto os 81 acertos da reserva 2×2 fecharam contato. A posição da primeira linha é reproduzível por teclado. Na faixa −7, o aço precisa descer para chegar à borda. Nos quatro vãos da faixa +7, ele precisa subir de 2 a 5 px depois que o personagem desliza pela colisão. Os cinco gestos apontam para (9, 20). Use a geometria da reserva admitida para orientar o ajuste. Os casos da mesma direção nos dois tamanhos permitem verificar se o reparo fecha o contato no 1×1 e preserva a pose livre, a célula e o relógio. O teste usou a picareta inicial. Os três níveis melhorados e o cobre autoral posterior ficam fora desta medição.

## Reprodução

Execute na pasta principal com os [pinos da primeira rodada](sources01.json) e os [pinos dos focais](sources02.json) vigentes. O motor usa progresso isolado e grava em caminhos novos.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/continuous01'
python -B "$work/run_continuous01.py" --godot $godot --output test-results/e1_continuous_scan_all01
foreach ($direction in 'down_left', 'up_left', 'up', 'up_right') {
    python -B "$work/run_continuous02.py" --godot $godot --output "test-results/e1_continuous_scan_focal02_$direction" --sizes 2x2 --direction $direction
}
python -B "$work/archive_continuous01.py" --archive test-results/e1_continuous_scan_w03_raw01.zip --receipt "$work/native_receipt01.json"
~~~

A primeira execução retorna código 1 pela rota parcial de 2×2. O arquivo integral conserva essa saída e os quatro focais seguintes. Use nomes novos para novas execuções ou um checkout isolado dos pinos.
