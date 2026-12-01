# Contato da picareta no cobre autoral 2×2

A leitura instrumentada repetiu os 128 gestos dos quatro níveis no pacote histórico do commit `cb76d1e4`. Os pés, célula, HP, energia, recompensas e marcas coincidiram com os laudos arquivados. Dos 64 acertos, 15 perderam a marca na troca para a arte autoral. Em todos os 15 casos, o observador recebeu a composição e a superfície assinadas e devolveu `PresentationRefused:no_closed_pixel_contact`. Todos os pixels de aço do K2 estavam visíveis. Afastar a camada do corpo ou a do minério na medição preservou o mesmo vão.

A segunda medição reaplicou os mesmos pixels de aço às duas silhuetas, preservando o registro. Os perfis têm canvas e âncoras de chão, ordenação e impacto iguais. A troca da máscara por si só explica a perda do contato em sul, sudoeste e noroeste. A oeste, a troca torna insuficiente o deslocamento horizontal que resolvia o controle.

| Vista | Casos | K2 | Vão autoral | Menor deslocamento de teste do aço (x, y) |
| --- | ---: | ---: | ---: | --- |
| O | 4 | 140 ms | √5 px | (−2, +1) |
| S | 4 | 190 ms | 5 px | (−3, +4) |
| SO | 4 | 190 ms | 1 px | (0, +1) |
| NO | 3 | 140 ms | √2 px | (−1, −1) |

Os deslocamentos testam só a máscara da cabeça. São medidas da margem a recuperar, sem validação de mãos, articulações ou continuidade da animação.

- **Oeste.** O controle encosta com X−1. No cobre autoral, X0, X−1 e X−2 deixam vãos de √5, √2 e 1 px. A receita W04 aceitou a assinatura autoral e permaneceu em zero porque nenhuma tentativa fechou a borda. O primeiro piloto deve testar o componente vertical ligado à superfície admitida, com a palma no cabo e a manga alinhada na transição.
- **Sul.** O aço de contato está 5 px distante da nova borda. Prepare uma pose admitida com a inclinação do tronco e alcance do braço necessários, articulada com a ponte de 164 ms e a recuperação. Preserve os pés, a autoridade da célula e o evento de 190 ms.
- **Sudoeste.** O afastamento é de 1 px abaixo da ponta já visível. Teste a projeção de 1 px na pose admitida, com a pegada no cabo, e preserve a leitura da pose livre.
- **Noroeste.** A receita escolheu deslocamento e ângulo zero nos quatro níveis. As três falhas ocorreram com pés em (1004.095, 429.2994); a inicial com marca estava em (1003.534, 427.7765). Os ensaios cruzados devem repetir os quatro níveis nas duas posições e ao redor do limite da receita. O mínimo de (−1, −1) orienta uma projeção admitida com a pedra já selecionada.

[Recibo de cada golpe](receipt01.json) · [Comparação das silhuetas](silhouettes01.json) · [Execuções](native_diagnosis01.zip) · [Pacote original](../native01/receipt01.json)

## Reprodução

A sonda roda sem janela e acrescenta a leitura de K2 antes de o golpe aplicar dano. Use uma cópia do projeto com os [pinos históricos](../sources01.json) e as três fontes geradas pelo ensaio de cobre autoral. O parâmetro `--project` aponta para essa cópia. O ensaio original usou uma cópia local de cenas, scripts, testes e ferramentas, com acesso às texturas e importações já presentes. O arquivador verifica os 15 casos contra o ZIP histórico.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/authored01/main01/diagnosis01'
$runs = "$project/test-results/e1_authored_contact_diagnosis01"
python -B "$work/run_diagnosis01.py" --godot $godot --project $project --output $runs
python -B "$work/archive_diagnosis01.py" $runs --output test-results/receipt_authored_contact01.json
python -B "$work/compare_silhouettes01.py" $runs --output test-results/silhouettes_authored_contact01.json
~~~
