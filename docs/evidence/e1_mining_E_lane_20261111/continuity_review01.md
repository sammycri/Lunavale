# Continuidade do golpe leste

As 127 observações anteriores cobrem seis alturas dos pés dentro de seus tiles. No cobre 2×2, todas vieram da fileira inferior. As alturas analisadas ficam aproximadamente entre −5,72 e +5,71 px do centro do tile.

O ensaio `audit_east_continuity01.py` liga as três poses K2 por uma curva periódica C¹, capturada pela altura dos pés no início do golpe. A picareta continua rígida e o ponto no aço continua o mesmo. A curva passa por 123° em −5,75 px, 102° em 0 px e 84° em +5,75 px. Entre +5,75 px e −5,75 px do próximo tile, ela fecha sem salto de ângulo ou da posição da empunhadura. O ensaio aplica as palmas autorais mais próximas ao reconstruir o arquivo. Uma integração precisaria de poses de braço intermediárias verificadas nos mesmos soquetes.

A curva reproduziu os 39 contatos e 88 vazios do arquivo. O ensaio de posições reservadas mediu 64 fases por fileira, 93 posições horizontais por fase, o cobre 1×1 e as duas fileiras do 2×2. Mesmo antes da oclusão pelos braços, na fileira superior do 2×2 houve divergência em 1.547 das 5.952 posições. A 9 px do limite esquerdo do tile, 34 das 64 fases ficaram sem seleção e contato simultâneos, contra 36 na regra em três faixas. A fileira inferior manteve seleção e toque nas 64 fases nesse mesmo X. São amostras geométricas com as artes arquivadas. A acessibilidade de cada aproximação precisa ser conferida no motor.

| Prioridade | Acesso pelo lado esquerdo | Fase Y | Primeira seleção X | Primeiro toque X |
| --- | --- | ---: | ---: | ---: |
| 1 | Cobre 2×2, fileira superior | +0,25 | −20,00 | ausente até −9 |
| 2 | Cobre 2×2, fileira superior | −5,75 | −17,50 | ausente até −9 |
| 3 | Cobre 2×2, fileira superior | +5,75 | −20,50 | −9,75 |
| 4 | Cobre 2×2, fileira inferior | +15,75 | −20,00 | −11,75 |
| 5 | Cobre 1×1 | +15,75 | −20,00 | −22,75 |

X é relativo ao limite esquerdo do tile. Os números da tabela usam a curva periódica. A fase +0,25 na fileira inferior do mesmo minério seleciona em X−20 e toca em X−21,75. A diferença entre as duas fileiras indica que interpolar o movimento dos braços resolve a troca de faixa, mas a face visível do minério ainda precisa oferecer contato compatível com a seleção em ambos os tiles.

Para medir as posições no motor, use `test_mining_scan_east_holdout01.gd.txt` como `tests/test_mining_scan_east_holdout01.gd`. A bancada usa a pose discreta validada como controle, caminha por entrada normal e preserva cada discrepância no relatório. Defina `LUNAVALE_MINING_REVIEW_VIEW=right`, `LUNAVALE_MINING_REVIEW_FOOTPRINT=2x2`, `LUNAVALE_MINING_REVIEW_EAST_ROW=top` e `LUNAVALE_MINING_REVIEW_EAST_HOLDOUT=critical` para começar. Use `--only-60` e um diretório novo em `--evidence-root`. As opções `bottom`, `boundary` e `seam` ampliam o conjunto. A bancada e a curva permanecem em revisão privada.
