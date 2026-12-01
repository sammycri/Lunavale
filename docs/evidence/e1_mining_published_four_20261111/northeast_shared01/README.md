# Nordeste com o cobre comum

A bancada privada comparou a pose K2 publicada da picareta inicial, usando o seletor de célula do piloto, sobre os minérios antigos e os mesmos PNGs de cobre comum usados no leste e oeste. Foram 12 ações a 60 Hz, 2.644 verificações, 77 amostras pareadas de aproximação e 22 de deslizamento após a primeira colisão. Cada tamanho usou um minério de um piso gerado. A caminhada, a seleção da ferramenta e o golpe usaram o fluxo real de entrada.

| Reserva | Balanço livre | Primeiro golpe admitido | Primeiro golpe na colisão |
| --- | --- | --- | --- |
| Cobre 1×1 | Sem dano, custo ou efeito. Vão de 46,69 px. | Metal encosta, uma marca, HP 2→1 e custo de 4. | Metal encosta, uma marca, HP 2→1 e custo de 4. |
| Cobre 2×2 | Sem dano, custo ou efeito. Vão de 53,04 px. | HP 2→1 e custo de 4. Vão de 4,24 px e nenhuma marca. | Metal encosta, uma marca, HP 2→1 e custo de 4. |

A troca de arte preservou todas as classes de contato da amostra. No 1×1, a pose K2 projetada toca o cobre três vezes sem admissão da célula, em duas aproximações e no último passo do deslizamento. No 2×2 há três leituras de admissão sem contato óptico. O K2 do primeiro golpe admitido tem os pés em `(533.3231, 172.1455)` e alcança `(17, 4)`, célula inferior da reserva com origem `(17, 3)`. Na aproximação para a colisão, a primeira célula admitida ocorre com os pés em `(533.5790, 171.7314)` e vão de 3,61 px. O toque ocorre dois passos de 60 Hz depois, com os pés em `(536.2189, 169.0916)`. Todos os 12 passos de deslizamento do 2×2 preservaram contato e admissão.

A falha do 2×2 também existe no atlas antigo, na mesma posição e com o mesmo vão. Um ajuste futuro deve revisar a trajetória da cabeça antes de publicar o contato nordeste e manter a célula como autoridade de dano e custo. As leituras durante a caminhada projetam K2 sobre os pontos registrados. Elas não validam a continuidade visual do golpe, outras posições ou os três tiers de melhoria.

## Reprodução

A partir da raiz original, rode `python -B docs/evidence/e1_mining_published_four_20261111/northeast_shared01/build_ne_common01.py --materialize`. Rode `run_ne_common01.py` na mesma pasta com `--godot <executável de console> --output test-results/<pasta nova>`, e passe essa pasta e o nome de saída sem extensão a `archive_ne_common01.py`. O Main foi executado com o script `74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26` e projeto `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. As assinaturas dos arquivos e a igualdade antes e depois ficam nos relatórios. Nenhuma cena, fonte de produção ou arte foi alterada.

O [recibo](native_ne_common01.json) contém coordenadas, classificação e efeitos. O [arquivo](native_ne_common01.zip) preserva os quatro relatórios nativos e os logs, incluindo a primeira tentativa abortada por tipagem da bancada antes de qualquer amostra.
