# Cristal 1×1 ao norte em 144 Hz

A candidata privada corrige os 12 vãos do ensaio de 144 Hz da semente 81427. Nas três posturas, o aço estava a 1 px do contorno projetado do cristal. O teste por teclado mantém cada célula e recurso já selecionados. A marca passa a cair dentro da própria célula nos quatro níveis.

| Ensaio | Vãos de origem | Fechados | Restantes |
| --- | ---: | ---: | ---: |
| Cristal 1×1 a 144 Hz, semente 81427 | 12 | 12 | 0 |
| Cristal 1×1 a 60 Hz, semente 82424 | 28 | 16 | 12 |
| Cristal 1×1 a 60 Hz, semente 84418 | 28 | 16 | 12 |

A correção aplica ao equipamento rígido, em K2, o menor deslocamento aprovado pela marca de borda ou sobreposição. As opções têm até 1 px no eixo horizontal e 2 px no vertical. A geometria, o ID, o tamanho e o SHA do cristal são verificados antes da escolha. A célula continua decidida pela mira já admitida. A posição do equipamento só pode mudar se as duas âncoras de pega permanecerem inteiramente cobertas pelo corpo assinado de K2 em vizinhança de 3×3 px. O corpo, pés, fonte, ângulo, escala e camadas permanecem iguais. A preparação já assinada precisa ter zero sobreposição visível nas duas chaves. A escolha acontece antes do relógio e permanece congelada até o recolhimento.

A comparação nativa preserva todas as outras vistas, posições de caminhada, limites de colisão, seleção e gesto livre em cada ensaio. O controle autoral 2×2 da semente 82424 repete o relatório inteiro de contatos, incluindo os 320 pontos amostrados ao norte. No 1×1, todas as amostras norte fora dos vãos corrigidos ficaram idênticas. Os 12 golpes pagos de 144 Hz tiveram um único callback, débito de 4 de energia, o HP esperado e retorno ao repouso. As 252 amostras de preparação não anteciparam a marca ou o dano. K2 continua em 140 ms. O primeiro passo de simulação que cruzou esse limiar ocorreu em 145,833 ms. Cada golpe manteve os pés, corpo e comandos fora de K2 iguais aos da família base.

Nas duas sementes de 60 Hz restam as mesmas três posturas relativas, cada uma em quatro níveis. Os vãos são de 3,606 px na faixa −3,25 no passo 30, 3,606 px na faixa +10,5 no passo 29 e 5 px na faixa +10,5 no passo 30. As células são (7, 9) e (26, 5), piso 8. O raster reproduziu contagem de aço e distância em todos os 68 contraexemplos de origem. As três posturas restantes de cada semente exigem outro alcance de K2 e revisão de pega em escala natural. A prova ocorreu em execução sem janela e em cópia privada.

## Reprodução

Aplique [rates_patch01.diff](rates_patch01.diff) na base `combined05` ou [seeds_patch01.diff](seeds_patch01.diff) na base `combined04` em projeto privado. Aplique apenas o trecho do helper e o do leitor equivalente caso o leitor conjunto já tenha avançado. [prepare01.py](prepare01.py) copia fontes e valida os 110 ou 99 pinos antes de fazer essa aplicação. Os casos das sementes usam a cópia privada arquivada `test-results/mining_seed_sweep_private03`. A execução das matrizes usa `tools/run_scoped_candidate.py` com `--mode headless`, os scripts declarados em [rates_pins01.json](rates_pins01.json) e [seeds_pins01.json](seeds_pins01.json), mais `--sweep-crystal` ou `--sweep-large`. Defina `LUNAVALE_SWEEP_SEED` para as sementes alternativas. A bancada gerada `test_north_crystal_paid01.gd` recebe `--north-crystal-paid`.

O [recibo](receipt01.json) contém as posturas, marcas e vãos restantes. O [ZIP](native_north_crystal14401.zip) guarda relatórios, recibos de execução e logs dos cinco ensaios. As tentativas privadas anteriores com dependência JSON ausente ou uma cópia do script com codificação incorreta ficaram retidas em `test-results`. A preparação final usa arquivos assinados e cópia binária, com configuração pessoal preservada.
