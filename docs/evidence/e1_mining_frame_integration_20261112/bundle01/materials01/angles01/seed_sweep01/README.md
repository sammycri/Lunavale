# Mineração em duas sementes e aproximações fracionárias

A bancada abre uma história privada pelo título e carrega um estado válido com a semente escolhida. No dia 1, as sementes de mundo 82424 e 84418 geram a mina com sementes efetivas 83421 e 85415. Pedra usa o mapa do bosque. As reservas 1×1 vêm da geração padrão e o cobre 2×2 usa a configuração de geração V2 com reservas mistas.

O controlador privado combinado04 usa as mesmas fontes e os mesmos atlas assinados. A bancada procura uma partida caminhável fora de qualquer admissão para cada direção e faixa −10,5, −3,25, 0, +3,25 e +10,5 px. Na mina, a célula inicial também precisa estar ligada à entrada pela navegação. Após a chegada controlada, o personagem percorre a aproximação com eventos de teclado a 60 Hz até o primeiro bloqueio pelo depósito. A cada posição admitida, Espaço congela os pés, a célula e o alvo. O teste lê a cabeça da picareta e cancela o gesto antes do dano.

A matriz terminou 1.560 percursos de nível, entre as duas sementes. As dez combinações sem partida válida são leste +10,5, uma por semente e configuração. Nessa faixa, a projeção cruza a linha da célula pretendida. Os laudos preservam todos os pisos tentados e os motivos de recusa. A ausência vale para a aproximação pesquisada.

| Semente | Superfície | Impactos admitidos | Vãos | Testemunho fora da célula |
| --- | --- | ---: | ---: | ---: |
| 82424 | Pedra 1×1 | 1.640 | 52 | 0 |
| 82424 | Cobre 1×1 | 1.640 | 72 | 0 |
| 82424 | Ferro 1×1 | 1.640 | 100 | 0 |
| 82424 | Cristal 1×1 | 1.640 | 84 | 0 |
| 82424 | Cobre 2×2 | 1.740 | 308 | 152 |
| 84418 | Pedra 1×1 | 1.640 | 48 | 0 |
| 84418 | Cobre 1×1 | 1.640 | 72 | 0 |
| 84418 | Ferro 1×1 | 1.636 | 100 | 0 |
| 84418 | Cristal 1×1 | 1.640 | 84 | 0 |
| 84418 | Cobre 2×2 | 1.740 | 312 | 156 |

## Impacto nordeste no combinado05

A repetição por teclado reproduziu exatamente os percursos, pés e células do combinado04. A pose nova fechou 240 vãos 1×1, com zero perdas. Permaneceram oito vãos de cristal, quatro níveis em cada semente, todos no piso 8, faixa −10,5 e passo 28. A separação é de 2,83 px em profundidade −10. Em 82424, os pés estão em (1046,639; 207,417) e a célula é (33,6). Em 84418, os pés estão em (342,639; 335,417) e a célula é (11,10). O controle nordeste 2×2 repetiu 424 contatos nas duas sementes.

## Testemunho dentro da célula 2×2

O teste repetiu as 3.480 poses 2×2 com a mesma configuração e sem mudar o seletor ou a apresentação. Para cada pose registrou o resultado do controlador, o testemunho sem recorte e o testemunho limitado à área da célula congelada.

| Testemunhos originais na célula vizinha | Área dentro | Aresta dentro | Só vértice dentro | Sem contato dentro |
| --- | ---: | ---: | ---: | ---: |
| 82424 | 136 | 8 | 0 | 8 |
| 84418 | 136 | 8 | 0 | 12 |
| Total | 272 | 16 | 0 | 20 |

Os 20 sem contato interno são cinco apoios no piso 1, faixa +3,25, com os quatro níveis. Em 82424, NW passo 8 seleciona (25,16) e toca (24,16), e NE passo 8 seleciona (24,16) e toca (24,15). Em 84418, NW passos 3 e 4 selecionam (6,9) e tocam (5,9), e NE passo 8 seleciona (5,9) e toca (5,8). Os 620 vãos originais continuam sem testemunho na leitura limitada.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/seed_sweep01'
python -B "$work/run_seed_sweep01.py" --godot $godot --output test-results/seeds04_novo
python -B "$work/run_seed_sweep01.py" --godot $godot --output test-results/seeds05_ne_novo --profile combined05 --view northeast
python -B "$work/run_neighbor_witness01.py" --godot $godot --archive-project test-results/seeds04_novo --output test-results/seeds_2x2_novo --seeds 82424 84418
python -B "$work/archive_seed_sweep01.py" test-results/seeds04_novo test-results/seeds_laudo_novo --northeast-project test-results/seeds05_ne_novo --neighbor-project test-results/seeds_2x2_novo
~~~

O primeiro ensaio de repetição 2×2 leu os índices JSON como decimais e recusou a igualdade de arrays mesmo com os mesmos passos. A versão arquivada decodifica os índices como inteiros e confirma a igualdade de todos os dados originais antes de registrar as duas leituras de contato. [Recibo e apoios pendentes](receipt01.json) · [Relatórios e fontes materializadas](native_seed_sweep01.zip)

