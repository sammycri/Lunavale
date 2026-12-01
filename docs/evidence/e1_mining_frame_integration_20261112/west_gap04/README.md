# Contato oeste no cobre autoral 2×2

O piloto W05 ensaia uma diagonal de (−2,+1) quando a pose de impacto e as duas tentativas horizontais W04 deixam um vão. A nova tentativa só vale para o cobre 2×2 autoral que corresponde ao ID, caminho e hash de pixels assinados. Uma testemunha nova precisa confirmar a borda. A regra atua depois da seleção do golpe e preserva a posição dos pés, a célula e a transação.

A ferramenta e as palmas recebem o mesmo deslocamento inteiro. A manga W03 é usada durante K2 quando entra a diagonal, tanto no deslocamento líquido (−2,+1) quanto no (−3,+1) da borda da grade. O corpo conserva a origem e o restante do ciclo conserva suas poses. A continuidade da manga entre os quadros ainda precisa de revisão em movimento.

| Entrada oeste | Pés medidos | Resultado W04 | Resultado W05 |
| --- | --- | --- | --- |
| Cobre 2×2 no ponto arquivado | (627,3494 e 657,0878) | Golpe sem marca | Diagonal e marca em (604 e 663) |
| Borda na mesma célula | (627,9000 e 657,0878) | Golpe sem marca | Diagonal, grade −1 e marca em (604 e 663) |
| Controle horizontal | (627,3494 e 658,0878) | (−2,0) e marca | Mesmo contato e pose |
| Controle sem contato | (627,3494 e 656,0878) | Golpe sem marca | Mesmo resultado |
| Cobre 1×1 | (467,8178 e 207,7837) | Marca em (445,5 e 208,5) | Mesmo contato e pose |

A bancada usa o commit histórico do diagnóstico para copiar duas instâncias do projeto. O controle executa o leitor W04 original. A candidata recebe somente o [patch oeste](west_gap04.patch) e o [perfil W05](west_variants05.json). As cópias compartilham arte e importações em leitura e guardam seus próprios scripts e resultados. O ensaio usa movimento e uso da ferramenta por teclado em piso e progresso isolados.

As 40 sessões a 60 Hz passaram em 80 gestos e 10.420 verificações. Nas oito comparações reparadas, mudaram a pose de contato e a marca. Os 20 pares de gestos livres e os 12 pares de acertos de controle coincidiram integralmente. O [recibo](native01/receipt01.json) conserva os pinos e registra uma alteração simultânea no backlog da pasta compartilhada, observada durante o lote. As fontes instaladas e o ponteiro mantiveram seus hashes. [Laudos e fontes transformadas](native01/native_west_gap04.zip)

## Reprodução

Execute na pasta original com o Godot de console e as texturas já importadas. O destino precisa ser novo.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/west_gap04'
python -B "$work/run_west_gap04.py" --godot $godot --output test-results/e1_west_authoral04_repro
python -B "$work/archive_west_gap04.py" test-results/e1_west_authoral04_repro --output test-results/e1_west_authoral04_archive
~~~

O runner recupera as cinco fontes privadas históricas por hash na cópia local ou no ZIP arquivado. As fontes instaladas, o ponteiro de mineração e o backlog são medidos antes e depois.

O [ensaio conjunto](../bundle01/follow02/native03/receipt01.json) integrou o piloto aos outros ajustes e repetiu os quatro acertos que antes tinham vão. A [revisão gráfica](../bundle01/follow02/native03/oeste_noroeste_2x.png) mostra a ligação da manga nas poses de preparação, impacto e recolha da inicial e da lunar.
