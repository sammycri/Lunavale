# Impacto nordeste na candidata conjunta

A quinta rodada acrescenta o [impacto e recolhimento nordeste](../northeast_windup01/k2_recovery01/README.md) à [quarta rodada](../combined04/README.md). O atlas usa os tempos 140, 180, 213 e 246 ms e retorna ao recorte original aos 279 ms. A escolha preserva a célula e só usa a pose adicional quando o quadro original deixa um vão. A terceira preparação continua assinada e a reserva 2×2 mantém seu gesto.

Na matriz de referência a 60 Hz, as 384 caminhadas atingiram **4.132 contatos visíveis**. Os 72 vãos anteriores receberam contato na mesma célula. As outras 4.060 amostras permaneceram idênticas. No ferro, 12 golpes efetivos (quatro níveis a 30, 60 e 144 Hz) repetiram o custo de 4, uma marca em (485; 464,5), dano único, recompensa somente na quebra e retorno ao repouso. As provas do oeste, da quina do cristal, dos 64 impactos leste de cobre 2×2, dos 16 controles W03 e do piso misto passaram. [Recibo da matriz de referência](native01/receipt01.json)

A prova em janela do ferro mostrou um antebraço de apoio comprido demais no impacto e uma mudança brusca da perna traseira no início da recolha. A animação ficou retida para redesenho localizado. A marca e os custos da captura passaram. [Prancha comparativa e laudo gráfico](../northeast_windup01/k2_recovery01/graphics01/README.md)

## Caminhadas com passos de tamanhos diferentes

A repetição usa o mesmo mundo da semente 81427 e muda o intervalo de atualização por teclado. Os passos mais curtos a 144 Hz alcançam frações da posição que ficam entre as amostras de 60 Hz. Cada taxa percorreu 384 rotas, sem alterar a colisão, o seletor ou a duração lógica do golpe.

| Atualizações | Posições admitidas | Contatos | Vãos visíveis |
|---|---:|---:|---:|
| 30 Hz | 2.092 | 2.092 | 0 |
| 60 Hz | 4.132 | 4.132 | 0 |
| 144 Hz | 9.496 | 9.404 | 92 |

Os 92 vãos são 32 noroeste, 24 sudeste, 16 sudoeste, 12 norte e oito sul. O ensaio cancela os golpes da matriz antes da transação e deixa os gestos livres completarem o relógio. Os vãos seguem abertos. As [duas sementes adicionais](../seed_sweep01/README.md) confirmaram novos vãos e distinguiram marcas deslocadas de ausência de contato dentro da célula no cobre 2×2. A campanha da quinta rodada repetiu os 12 pisos e as mesmas 69 transações da referência, incluindo células, marcas, custos, melhorias e recarga. A prova usa a arte nordeste retida na revisão gráfica.

[Resultados por vista a 30 e 144 Hz](rates01/receipt01.json) · [Registros de caminhada](rates01/native01.zip) · [Fontes e relatórios da candidata](native01/native01.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01'
python -B "$work/combined05/run_combined_mining05.py" --godot $godot --joined-run test-results/mina_conjunta04 --output test-results/mina_conjunta05 --only campaign stone copper iron crystal nw-large west-paid corner0 corner1 corner2 corner3 ne-paid-0-30 ne-paid-0-60 ne-paid-0-144 ne-paid-1-30 ne-paid-1-60 ne-paid-1-144 ne-paid-2-30 ne-paid-2-60 ne-paid-2-144 ne-paid-3-30 ne-paid-3-60 ne-paid-3-144
python -B "$work/combined01/run_combined_large01.py" --godot $godot --joined-run test-results/mina_conjunta05 --output test-results/mina_conjunta05_grande --round 05
python -B "$work/combined05/run_input_rates05.py" --godot $godot --joined-run test-results/mina_conjunta05 --output test-results/mina_conjunta05_taxas
python -B "$work/combined05/archive_input_rates05.py" test-results/mina_conjunta05_taxas test-results/mina_conjunta05_taxas_laudo
python -B "$work/combined05/archive_combined_mining05.py" test-results/mina_conjunta05 test-results/mina_conjunta05_grande test-results/mina_conjunta05_laudo --campaign
~~~
