# Varredura de mineração para oeste

Os ensaios anteriores da picareta inicial pararam no primeiro acerto com vão, de 4,24 px no cobre 1×1 e 2 px no 2×2. Esta bancada registra toda a aproximação pela direita até o bloqueio físico do próprio minério. Cada percurso conserva a pose oeste publicada, o ponto de seleção que já existia na bancada, o piso gerado, os vizinhos, o ID e o HP do cobre.

Ative `test_mining_scan_west_faces01.gd.txt` como `tests/test_mining_scan_west_faces01.gd`. Execute em modo headless com `--only-60` e uma saída nova em `--evidence-root`. As variáveis têm o prefixo `LUNAVALE_MINING_REVIEW_` e usam `VIEW=left` nas três execuções.

| `FOOTPRINT` | `WEST_ROW` | Acesso |
| --- | --- | --- |
| `1x1` | `single` | Borda leste do tile único |
| `2x2` | `top` | Borda leste da fileira superior |
| `2x2` | `bottom` | Borda leste da fileira inferior |

Cada execução usa três alturas de aproximação, centrada e deslocada em −5 e +5 px no eixo Y. O relatório conserva as coordenadas efetivas e, a cada passo, registra seleção, toque, vão e cobertura quando o minério é desenhado depois do ator. O deslocamento incompleto só conta como colisão com o minério quando a mesma posição seria caminhável ignorando unicamente o ID do alvo. As divergências ficam no relatório para análise. O ensaio não aciona golpes nem altera o estado dos minérios.

A bancada aceita os seletores assinados da rede anterior e da rede 03. Para a 03, usa `local_release_gate03.json` quando presente ou o diário já promovido em `test-results/e1_net_retake_promotion_01/`, com o recibo e o preflight conferidos. O caminho de um diário diferente pode ser fornecido por `LUNAVALE_MINING_REVIEW_NET_PROMOTION_RECEIPT`. A ativação temporária da rede 03 para a bateria completa não atende ao pin de promoção.

O [sucessor 02](test_mining_scan_west_faces02.gd.txt) evita a colisão de nome do teste inicial. A [varredura nativa](native_west_faces02.json) completou 191 passos nas três rotas. Foram 36 posições em que a mira já selecionava o minério e o aço ainda não tocava. Na rota 1×1 com deslocamento −5 e no centro da fileira superior 2×2, o vão persistiu até a colisão. A varredura confirma o bloqueio a corrigir.
