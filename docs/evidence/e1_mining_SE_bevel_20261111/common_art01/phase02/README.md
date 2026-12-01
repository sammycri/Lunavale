# Mineração sudeste com balanço livre separado do contato

Piloto privado da picareta inicial voltada para sudeste, com uma ocorrência de cobre comum por tamanho. A pose livre move as duas mãos e a origem da ferramenta juntas em (0, −3) px do mundo. A ferramenta rígida gira a 1,98 rad na pose K2. Os pés, o registro do corpo e as poses de preparação e recuperação mantêm as mesmas coordenadas. Para o alvo admitido, o quadro K2 existente continua com ângulo de 2,10 rad. A seleção por célula continua determinando o acerto.

## Resultado nativo

Godot 4.7.2 headless a 30, 60 e 144 Hz. Cada tamanho cobriu balanço no centro da célula, primeiro passo que admite um golpe e primeiro passo bloqueado pela colisão da pedra, com amostras de aproximação e deslizamento. As assinaturas dos arquivos do projeto conferiram antes e depois, e o banco privado restaurou o estado em todas as execuções.

| Cobre | Ações | Verificações | Vão livre em K2 | Contatos antecipados nas amostras, controle → candidato |
| --- | ---: | ---: | ---: | ---: |
| 1×1 | 9 | 928 | 5 px | 19 → 0 de 60 |
| 2×2 | 9 | 954 | 4 px | 21 → 0 de 86 |

Os 12 acertos mantiveram contato fechado do metal, um único efeito, energia −4 e HP 2→1. Os seis golpes livres preservaram energia e HP e não emitiram efeito. A comparação literal com o cobre comum anterior preservou célula, minério, percurso, acertos, HP, débito, contorno e efeito. Os vetores das transições K1→K2→K3 preservaram o sentido de cada trecho. O maior desvio medido nas duas empunhaduras foi 1,394 px. As leituras intermediárias projetam K2 sobre a caminhada e o deslizamento. A avaliação de todo o arco em movimento, as demais direções e os demais níveis de equipamento ficam fora deste resultado headless.

## Busca e controle da medição

A busca fracionária mediu 1.797.552 transformações rígidas com mãos fixas. Das 244.967 dentro de 2 px de erro nas empunhaduras, a melhor preservou um contato precoce no 2×2 e introduziu dez regressões no 1×1. Em uma posição-limite do 2×2, a correção exigiu pelo menos 2,219 px de separação entre os pontos de empunhadura. O registro está em `fractional_phase01.json` e `pointwise_witness01.json`.

Com a translação conjunta das duas mãos e da ferramenta apenas na pose livre, o menor deslocamento da faixa testada foi 3 px. O candidato removeu as antecipações nos 12 registros únicos sem admissão e preservou os 66 admitidos no recorte offline. A varredura inicial está em `free_pose_search01.json` e a faixa ampliada que localizou a solução está em `free_pose_search02.json`.

As duas primeiras versões da prova nativa falharam no 1×1. O observador reaproveitava a máscara rasterizada de um ângulo ao medir o outro porque a chave usava a definição e a imagem. A segunda prova confirmou que a escolha de apresentação já era a de acerto no caso reprovado. A terceira usa um observador separado para a pose livre e mede explicitamente 42 pixels de cabeça nesse ramo e 45 em cada pose admitida. O arquivo de evidência contém as duas contraprovas e a execução corrigida para os dois tamanhos.

## Reprodução

Gere e confira as fontes com `python -B docs/evidence/e1_mining_SE_bevel_20261111/common_art01/phase02/build_free_pose03.py`. Copie `review_main_mining_se_common01.gd.txt` da pasta anterior, `review_main_mining_se_free03.gd.txt` e `test_mining_se_free03.gd.txt` para `tests/` com os nomes correspondentes sem o sufixo `.txt`. Confira as três assinaturas em `native_review01.json`. Execute o banco uma vez por tamanho, com `LUNAVALE_MINING_REVIEW_SE_ART=common` e `LUNAVALE_MINING_REVIEW_FOOTPRINT=1x1|2x2`.

```powershell
python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_se_free03.gd --mode headless --timeout 180 --output res://test-results/<pasta-nova>
```

`native_review01.json` registra as comparações e os hashes. `native_se_free01.zip` contém os relatórios, a saída e os registros originais das seis execuções. A implantação no jogo normal depende da validação da família completa.

A captura posterior conferiu 93 quadros em três gestos no cobre 2×2 a 60 Hz. O gesto livre manteve a cabeça acima da pedra e as duas aproximações admitidas mantiveram contato e uma marca. A sequência mostra preparação, descida e retorno à postura de repouso. [Ciclo a 2×](visual01/ciclo_se_2x.gif) · [Recibo gráfico](visual01/receipt01.json)
