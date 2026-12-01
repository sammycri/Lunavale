# Contato nordeste da picareta inicial

Piloto privado com os dois PNGs comuns de cobre. As regras de alcance, linha de visão, seleção da célula inteira, ocupação, dano, energia e geometria permanecem as mesmas. Os balanços sem alvo e os acertos 1×1 executam a pose original. O piloto usa apenas a admissão já registrada para decidir a apresentação da ação.

A pose original deixava 4,24 px entre aço e minério na primeira admissão 2×2. A busca offline reproduziu as classes nativas e comparou 11.011 rotações e deslocamentos fixos sobre as duas reservas. Nenhum fechou o K2 sem introduzir novo desvio nas posições de controle. A busca por pixels adicionais no contorno também não encontrou suporte para o primeiro K2 que preservasse os controles. Os recibos `rigid_sensitivity01.json` e `head_support01.json` guardam as posições e candidatos.

A primeira revisão avançou mãos, parte superior e ferramenta rígida em (+3, −3) px. O avanço começa em 100 ms, chega ao máximo em 140 ms, mantém a chegada até 180 ms e termina em 246 ms. A passagem pela cintura mantém os pixels inferiores na posição original, inclusive no recolhimento. O gesto de aproximação inicial e a borda sul passaram. Pela borda oeste, o primeiro golpe admitido deixou 1 px de vão e, na colisão, a pedra ocluiu todos os 38 pixels da cabeça. O arquivo da segunda revisão conserva esses controles.

A revisão `depth02` usa (+4, −3) px. Só na chegada K2 de um 2×2 já admitido, quando o plano da pedra encobriria o ator, a camada de contato superior da picareta passa à frente da pedra. O corpo, as pernas e o restante do cabo permanecem nas camadas originais. A medição do efeito usa a mesma pose e partição do desenho, sem conceder dano ou mudar a célula.

A matriz depth02 executou 45 ações e 7.210 verificações a 30, 60 e 144 Hz, em duas rotas 1×1 e três rotas 2×2. Os 30 golpes admitidos chegaram com metal e uma marca. Os 15 balanços livres não consumiram energia nem geraram efeito. As rotas 2×2 cobrem a primeira admissão por `(17, 4)`, a colisão no oeste pela célula `(17, 3)` e outro minério pela célula sul `(30, 12)`. A caminhada usa input a 60 Hz. Os três relógios foram aplicados à ação e ao deslizamento posterior. A comparação pareada confere posição dos pés, reserva, custo, HP, alvo e contorno. As três leituras ópticas antecipadas do 1×1 da prova anterior permanecem em 60 Hz, sem mudar a apresentação original do gesto.

No deslizamento da rota sul, as projeções de K2 encontraram seis contatos antecipados já existentes e nove posições admitidas com vão de 1 a 4 px após cruzar o centro do minério. O K2 real das primeiras posições passou. Esses pontos são controles para a próxima revisão de alcance visual.

A revisão `depth03` mantém a inclinação vertical e reduz a horizontal ao cruzar o centro da reserva admitida. A transição usa a distância horizontal relativa à largura da própria reserva. O reteste executou 24 ações e 5.609 verificações. Os 16 acertos tiveram contato e uma marca, e os oito balanços livres ficaram sem custo ou efeito. A rota sul passou de nove vãos após admissão a zero nas amostras. Os seis contatos ópticos anteriores à admissão continuam presentes. Dois golpes reais novos, após oito e nove passos de deslizamento, chegaram com 0 px e uma marca na mesma célula `(30, 12)`. Os pontos correspondiam a vãos projetados de 1 e 3 px no piloto anterior.

O piloto continua privado. A bancada verifica geometria, composição dos comandos e efeito nativo, sem inspeção em janela. A animação contínua e o aspecto do torso e da sobreposição entre quadros ainda precisam de revisão visual. Os tiers de melhoria, outros minérios e posições fora das rotas medidas seguem em aberto.

A revisão gráfica posterior capturou 186 quadros em seis gestos nas faces oeste e sul do cobre 2×2. Os quatro acertos produziram uma marca, inclusive após nove passos de deslizamento. Na face oeste, a cabeça aparece sobre o minério no impacto e volta a ser coberta pelo volume durante o recolhimento. [Ciclo oeste](depth03/visual01/ciclo_ne_west_2x.gif) · [Ciclo sul](depth03/visual01/ciclo_ne_south_2x.gif) · [Recibo gráfico](depth03/visual01/receipt01.json)

## Reprodução

Na raiz, rode `python -B docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/build_ne_lean01.py --materialize` para materializar o controlador pai. Gere a assinatura da rota suplementar com `build_ne_lean_edges01.py` e materialize a revisão com `build_ne_lean_depth02.py --materialize`. Rode `run_ne_lean_depth02.py --godot <executável de console> --output test-results/<pasta nova>`. O Main `74167b3a` e o projeto `5bb294f9` são conferidos pelo executor. Os modelos e recibos ficam nesta pasta. O código temporário é isolado em `tests/` e pode ser removido após comparar seus hashes com os manifestos.

O [recibo nativo](depth02/native_ne_depth02.json) contém classificações, coordenadas e verificações. O [arquivo nativo](depth02/native_ne_depth02.zip) preserva as saídas da revisão, incluindo o ensaio focal e os controles de borda da primeira revisão.

Para a revisão de deslizamento, materialize com `build_ne_lean_depth03.py --materialize` e execute `run_ne_lean_depth03.py` com os mesmos argumentos de console e saída. O [recibo do deslizamento](depth03/native_ne_depth03.json) e o [arquivo nativo](depth03/native_ne_depth03.zip) preservam os resultados e a comparação pareada.
