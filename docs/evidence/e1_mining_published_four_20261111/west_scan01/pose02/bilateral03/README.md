# Cobre 2×2 com as duas faces revisadas

A coroa bilateral fecha o ressalto nordeste com uma transição de pedra ligada à massa. A segunda variante continua o mesmo plano pela face inferior direita. As duas preservam a coroa noroeste já testada, os 188 pixels dos veios de cobre, a última linha de apoio, o centro, os polígonos, a altura e a reserva de quatro tiles. Os arquivos continuam pendentes no catálogo privado. [Prancha 2×](bilateral_compare_2x01.png)

| Variante | Seleções W em 2×2 | Contatos W em 2×2 | Pré-toques W em 2×2 |
| --- | ---: | ---: | ---: |
| Face antiga, pose W revisada | 36 | 27 | 1 |
| Coroa bilateral | 36 | 32 | 1 |
| Coroa bilateral e face inferior | 36 | 36 | 1 |

O replay também preservou os 19 contatos nos 63 passos da fileira superior de leste. Nos seis relatórios adicionais de leste com cobre 2×2, preservou exatamente os 339 vãos nativos observáveis, inclusive as divergências já registradas. A prova usa os PNGs e as posições arquivadas. A variante nova ainda precisa da leitura real no motor. [Prova cruzada](bilateral_source_review01.json)

Na variante completa, os únicos desacordos entre aço e seleção nas 191 posições W são dois pré-toques. No cobre 1×1, o passo 14 da aproximação baixa toca a pedra enquanto a célula calculada é `(14,6)`. Na fileira inferior do 2×2, o passo 15 da aproximação alta toca a face enquanto a célula calculada é `(31,12)`. Os dois contatos usam pixels já opacos nas fontes anteriores. [Posições e células](west_lower_native_expectations01.json)

O arquivo `test_mining_scan_west_bilateral03.gd.txt` está pronto para ativação privada em `tests/test_mining_scan_west_bilateral03.gd`. Repita as três configurações da [varredura oeste](../../README.md) a 60 Hz. O teste exige os mesmos passos, células, vãos e quantidade de aço visível do replay e verifica um golpe real na colisão em cada fileira do 2×2. Os dois pré-toques permanecem no relatório.

A execução no jogo com o toque atualizado passou nos três recortes a 60 Hz. A bancada herdada rejeitou o hash anterior do toque. O sucessor pinou o adaptador e o comando de testes da publicação comprovada e preservou os demais controles. Foram 191 posições, 36 contatos admitidos no 2×2 e os dois pré-toques previstos. Os dois golpes por Espaço na colisão tiveram um efeito, custo 4 e HP de 2 para 1. [Recibo](native_west_bilateral_touch01.json) · [Relatórios do motor](native_west_bilateral_touch01.zip)
