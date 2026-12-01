# BL-033 — Minérios e reparo de Clóvis

Cobre salpicado de laranja, ferro laminado azul-acinzentado e cristal facetado violeta ganharam silhuetas próprias na Aurora da prévia E3. Cada veio continua a ocupar uma célula de 32 px, com a arte registrada em tela transparente de 40 × 40. A camada visual usa o mesmo apoio e ponto de impacto das superfícies originais. O desgaste reaproveita as rachaduras progressivas, o recuo e os fragmentos do sistema compartilhado. O gerador V1, as identidades de recursos e os recibos continuam a usar seus registros existentes. A troca de arte se aplica aos veios 1×1 na Aurora finita.

| Material | Prova em jogo | Proveniência |
| --- | --- | --- |
| Cobre, piso 1 | [Inteiro](copper_01_inteiro.png), [fragilizado](copper_02_dano.png), [quebra](copper_04_quebra.png) | [Cobre](../../../assets/art/e4_aurora/aurora_ore_copper.provenance.json) |
| Ferro, piso 8 | [Inteiro](iron_01_inteiro.png), [primeiro dano](iron_02_dano.png), [segundo dano depois de continuar](iron_03_dano.png) | [Ferro](../../../assets/art/e4_aurora/aurora_ore_iron.provenance.json) |
| Cristal, piso 8 | [Inteiro](crystal_01_inteiro.png), [quebra](crystal_04_quebra.png), [item no chão](crystal_05_no_chao.png) | [Cristal](../../../assets/art/e4_aurora/aurora_ore_crystal.provenance.json) |

## Percurso de progressão

O cenário `--e3-preview --aurora-ore` começa com os marcos de Rony e do elevador preparados e retira inimigos para isolar a mineração. O personagem entra pelas escadas no piso 1 e volta à superfície antes de descer pelo elevador ao piso 8. Usa a picareta inicial para extrair 1 cobre, 7 ferros e 6 cristais. Cada veio sofre golpes sucessivos, gera exatamente um item em uma posição do mundo e credita esse item uma vez após a coleta por proximidade. Um veio de ferro conserva o dano parcial após Salvar e Continuar.

O cenário prepara a transferência de Clóvis e os materiais que vêm de fora da mina. A receita de engrenagem usa três ferros e duas madeiras. Na bancada da oficina, Restaurar Clóvis consome os quatro ferros, quatro cristais e demais materiais da receita. Sobram dois cristais para o santuário. [Rota gráfica](percurso_grafico.txt), [rota sem janela](percurso_sem_janela.txt), [reparo na oficina](13_reparo_com_minerio_da_aurora.png), [código do percurso](../../../tests/test_e3_exteriors.gd)

## Amostra de suprimento

O [ensaio geométrico](../../../tests/test_aurora_ore_supply.gd) varre 512 sementes V1 em cada piso representativo com a fórmula `amostra × 104729 − 15485863`. A busca trata os dois portais e veios ainda inteiros como bloqueios. Ela admite um veio quando o corpo cabe em uma posição adjacente alcançável e reabre a célula para estimar a cadeia completa de extração. A amostra mede acesso no terreno original e deixa combate e danos para o teste com controles. [Resultado de 2.048 layouts](amostra_suprimento.txt)

| Piso | Cobre mínimo | Ferro mínimo | Cristal mínimo |
| --- | ---: | ---: | ---: |
| 1 | 15 | 0 | 0 |
| 5 | 7 | 12 | 0 |
| 8 | 0 | 14 | 8 |
| 12 | 0 | 17 | 9 |

A [regressão E2](regressao_incursao_e2.txt) passou por título, entrada, combate, saque, escada de retorno, nova expedição, baú e descida. Os perigos por faixa permanecem no BL-033.

