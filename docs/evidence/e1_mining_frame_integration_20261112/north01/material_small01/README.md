# Alcances de mineração norte 1×1 em pedra, cobre e ferro

A candidata privada fecha os vãos de pedra, cobre e ferro encontrados na caminhada norte nas sementes 82424 e 84418, usando a mesma célula e o mesmo recurso capturados pelo controle. Os 124 golpes focais por teclado tiveram uma única aplicação de dano, débito de 4 de energia, HP esperado, marca dentro da célula e retorno ao repouso.

| Material | Semente 82424 | Semente 84418 |
| --- | ---: | ---: |
| Pedra | 16 | 16 |
| Cobre | 20 | 20 |
| Ferro | 28 | 24 |

Os pequenos ajustes da picareta e os três recortes do cristal são suficientes para 100 posturas. As 24 restantes ficam na aproximação distante à esquerda. Ali a picareta gira 20° sobre a pega principal, sem deslocar a origem. O recorte reposiciona o punho traseiro e preserva a outra palma. O aço continua com 40–43 px visíveis, com erro de encaixe de até 0,584 px nas mãos. [Prancha de K2](north_material_far_preview01.png) · [Pinos e raster](far_art_receipt01.json)

Nesse alcance distante, o preparo anterior se projetava sobre a rocha antes de K2. A candidata reutiliza a preparação curta assinada do norte, com a ferramenta próxima ao ombro. As quatro amostras de ferro da semente 84418 no passo 12 precisam de mais 1 px vertical em K0 e K1. Os dois recortes adicionais preservam o apoio a partir da linha nativa 45 e mantêm uma e duas mãos conectadas respectivamente. O pequeno ajuste é selecionado só quando o preparo curto padrão ainda sobrepõe o alvo. [Prancha da preparação](north_material_preparation_preview01.png) · [Pinos da preparação](prep_nudge_receipt01.json)

O leitor preserva os acertos de cobre já aprovados. O reuso exige a superfície 1×1 assinada, o mesmo alvo admitido e marca de borda ou área na célula. A preparação e o impacto são escolhidos juntos antes do relógio. K2 continua em 140 ms e cada golpe a 60 Hz cruzou esse limiar em 150 ms. Os 124 golpes somam 1.116 amostras antes de K2 sem sobreposição, dano ou marca, com os pés fixos e a recuperação assinada preservada.

Os corredores completos das duas sementes fecharam 124 vãos de pedra/cobre/ferro e voltaram a fechar os 24 do cristal. As outras 2.408 amostras norte e 10.560 amostras nas demais vistas mantiveram resultados idênticos. O controle 2×2 na semente 82424 preservou as 320 amostras ao norte e 1.420 nas demais vistas. [Recibo](native_receipt01.json) · [Relatórios integrais](native_north_material_small01.zip)

## Reprodução

Parta do projeto de prova `test-results/mining_seed_sweep_combined07_a`. Em uma pasta privada nova, execute `stage_materials01.py <projeto> --far-prep` e `prepare_paid01.py <projeto>`. O primeiro verifica 144 pinos de origem e monta os candidatos de corpo antes do jogo. O segundo gera `tests/test_north_material_paid01.gd` e a lista das aproximações reproduzidas. Use `tools/run_scoped_candidate.py --mode headless` com `--north-material-paid` e a variável `LUNAVALE_SWEEP_SEED`. A matriz contínua usa o script `test_mining_seed_sweep01.gd` com `--sweep-stone`, `--sweep-copper`, `--sweep-iron`, `--sweep-crystal` ou `--sweep-large`.

[Patch do leitor](far_prep_materials_patch01.diff) · [Helper gerado](generated_helper01.gd.txt) · [Pinos do projeto privado](far_prep_source_pins01.json)

A cópia privada carrega os PNGs crus durante a montagem. Na integração, use o resolvedor de texturas do jogo com os mesmos hashes e preserve a seleção congelada antes do relógio. O piloto foi executado sem abrir janela.

O teste intermediário preservou os casos distantes enquanto o preparo ainda se sobrepunha ao minério. O relatório final foi gerado após corrigir esse preparo. Os executores e relatórios integrais ficaram em D: e o ZIP conferido foi copiado para este diretório.
