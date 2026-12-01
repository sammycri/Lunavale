# Probe de aproximação — seis condições, sem gate de aceite

Fonte nova: `tests/probe_copper_large_approach_distance.gd`, herdando a matrizd343 e Main0284f intactos. O autor não executou motor ou janela. `source_handoff01.json` fixa fontes e escopo. O GPU01 continua retido artisticamente; este probe não altera sua classificação nem produz um corretivo gráfico.

## Causa a separar

A pedra2×2 antiga caminhava até a primeira colisão física. A matriz de cobre parou no centro exterior mais um tick. As posições antigas eram mais próximas, sobretudo nas diagonais. Comparações CPU justas com as mesmas poses e as duas fontes mostram também uma diferença de massa/face: cobre mantém lacunas onde pedra se aproxima mais. Em E/W baixos já há aproximação geométrica entre pixels, mas a faísca projetada e presa à face superior permanece distante do ponto da ferramenta.

`causal_diagnosis01.json` guarda os12 contatos, método, distinção de cálculo CPU e PNG realmente aberto. O alcance25 não pode ser aumentado como atalho: o renderer desenha a pose rígida pelos grips/feet e valida a referência canônica. Há posições permitidas nas quais nem uma arte preenchendo toda a reserva contida64×64 alcançaria a ferramenta atual. O problema não se encerra só aproximando o teste ou redesenhando a rocha.

## Execução delimitada

Três pares: S direita (massa), SE (canto/alcance), E baixo (controle de superfície/FX). Cada um tem condição centro e primeira colisão, sempre em cena e progresso novos, mesmo pisoV2/ordinal/fontes/família e inimigos vivos. Cada condição aplica somente um gesto normal2→1, mantendo minério presente no contato e nenhum prêmio por quebra.

As duas condições primeiro caminham pelo mesmo procedimento de centro da matriz. A condição próxima segue pelo Input normal até a primeira diferença entre movimento esperado e obtido; deve ser a reserva do minério, com terreno livre e nenhum outro recurso no corpo tentado. Não há recuo, reposicionamento ou calibração para encontrar uma imagem favorável. A célula/intenção é validada após o movimento.

A cronologia registra o gesto completo e destaca os índices imediatamente antes, no primeiro K2 que altera HP e depois dele. Inclui aresta real resolvida, contato esperado, ferramenta/commands, feedback, pés, solo, origem da intenção e trace da colisão. Toda comparação óptica é observação, não assertiva de aprovação.

O primeiro ensaio cabe à coordenação em headless. `--capture` é opcional e recusa headless, reutilizando guardas persistentes de foco, viewport integral960×540, SHA dos pixels antes do encoder, PNG original e reabertura exata. A disponibilidade de janela continua dependendo da coordenação/usuário. Os seis extremos não provam um intervalo contínuo; um mapeamento CPU adicional continua opcional e não foi implementado neste lote.

## Resultado executado pela coordenação

As seis condições concluíram em headless (1.733 verificações/0) e com janela (2.669/0, 186 PNGs, 32,532 segundos). Foco permaneceu válido; a janela encerrou automaticamente. Os recibos independentes de [headless](../reference_affordance01/approach_headless_review01.md) e [GPU](../reference_affordance01/approach_gpu_technical_review01.md) conferiram 53 e 200 verificações, respectivamente. Fontes, strikes, condições e input são os mesmos, excetuando slots novos e metadados próprios de captura.

A caminhada adicional desloca a posição em 7,47 px em S, 12,17 px em SE e 3,73 px em E. A aresta resolvida da ferramenta acompanha o ator; a posição da faísca fica presa à mesma face. A distância entre essa aresta e a faísca diminui de 16,00 para 10,02 px em S, de 25,36 para 13,52 em SE e de 11,60 para 9,88 em E. Esses valores medem duas âncoras, não o vão entre todos os pixels opacos, nem uma certificação óptica. Aproximar ajuda parcialmente e não resolve o conjunto.

O [arquivo literal recuperável](../runtime_execution01/archives03/approach_diagnostic01.zip) inclui as duas execuções. O piloto GPU01 permanece retido; `is_gate:false` e `art_accepted:false` continuam válidos neste diagnóstico. BL-007.08 registra a decisão e o reparo ainda necessários.

A [leitura artística dos 186 quadros](GPU_review01/review01.md) confirmou vão persistente em S e SE nas duas condições. E inferior encosta na parte frontal, mas conserva a resposta no topo. Nenhuma das seis condições foi aprovada como correção; os recortes e pranchas auxiliares preservam as coordenadas dos originais.
