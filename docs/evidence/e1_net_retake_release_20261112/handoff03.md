# Ensaio da família 03 da rede

O ponteiro publicado continua na família anterior. O [ponteiro candidato](net_pointer_candidate03.json) seleciona a família 03 com as oito vistas. O Main continua em `514a4e22`, com a vara ativa. A troca em ensaio altera somente os bytes do ponteiro da rede.

A [proposta da bateria](run_legacy84_net_candidate03.py) mantém as 84 posições e os 31 caminhos de relatórios protegidos. As cinco suítes atualizadas ficam nas mesmas posições e usam um helper que lê a abertura do perfil assinado. Os quatro testes finais de sementes e regador usam as mesmas fontes e listas de hashes do Main ativo.

| Posição | Cenário |
| --- | --- |
| 52 | Movimento em oito vistas. As dez posições do alcance anterior ficam como erros. Dois novos alvos positivos demonstram as aberturas das diagonais traseiras. |
| 58 | Toque preserva captura na posição corrente e recusa do alvo anterior a 34 px. |
| 65 | Integração preserva a captura leste, o erro no alcance anterior e a vida dos insetos fora de mira. |
| 67 | Atalho de teclado preserva a captura sul, a recusa do alvo anterior e a taxa nativa de sucesso. |
| 68 | Contato a 30, 60 e 144 Hz. O obstáculo bloqueia a linha de visão dentro da abertura sul, com dois pontos de apoio válidos. |

```powershell
python -B docs/evidence/e1_net_retake_release_20261112/run_legacy84_net_candidate03.py --preflight-only --prepare-tests
python -B docs/evidence/e1_net_retake_release_20261112/rehearse_profile03.py --only-net --godot '<Godot console>' --output res://test-results/e1_net_retake_changed5_01
python -B docs/evidence/e1_net_retake_release_20261112/rehearse_profile03.py --godot '<Godot console>' --output res://test-results/e1_net_retake_full84_01
```

A preparação escreve apenas os cinco sucessores e o helper novo. A transação guarda o ponteiro anterior, exige os hashes do Main e do perfil, e verifica o recibo dos relatórios. O ponteiro original volta depois da execução, inclusive quando o worker retorna falha. A transação preserva o log completo. Em caso de interrupção abrupta do processo, confirme que o worker parou e use `rehearse_profile03.py --recover res://test-results/<ensaio>`.

A verificação estática passou com 84 suítes e 31 saídas protegidas no jogo publicado. Uma simulação isolada verificou restauração exata do ponteiro com sucesso e falha do worker. O [ensaio das cinco suítes alteradas](native_changed5_receipt01.json) passou no Godot. O ponteiro publicado e os 31 relatórios protegidos foram restaurados. A bateria integral de 84 posições continua pendente. [Hashes dos sucessores](regression_sources03.json)

