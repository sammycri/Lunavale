# Ferramentas de campo na prévia da E2

23/11/2026 · Godot Compatibility no Windows. A sessão abriu pelo título com inventário de teste em um progresso isolado. Cada caso usou tecla de seleção e clique reais após a chegada declarada. O movimento e as transações avançaram em passos de 60 Hz. A captura preservou um quadro nativo a cada dois passos.

| Ferramenta | Casos | Resultado |
| --- | --- | --- |
| Picareta | 64 com pedra 1×1 ou vazio. Mais 64 com cobre 2×2 ou vazio. Oito direções e quatro tiers em cada grupo. | Na pedreira, a célula adjacente escolhida acionou o contato no instante de cada vista. O primeiro golpe inicial no cobre reduziu o HP. A quebra pagou uma única recompensa física. No vazio, o gesto chegou ao repouso sem alteração do minério. [Cardinais](01_picareta.png) · [Diagonais](02_picareta_diagonais.png) |
| Rede | 12 no Bosque de dia e 12 no Brejo à noite. Seis vistas, com inseto gerado e no vazio. | A descida da rede ocorre após o preparo. A abertura captura em um contato aos 160 ms. A revisão substituiu as asas retangulares por três perfis de batida de asas e acrescentou o brilho pulsante do vaga-lume. O inseto visível e o teste da rede usam a mesma posição. [Rede](03_rede.png) · [Insetos ampliados](06_insetos_2x.png) |
| Vara | 48 em seis vistas e quatro tiers, à margem natural do lago e em terra seca. | Em terra, a vara fez o gesto inteiro e voltou ao repouso. Na água, houve arremesso, boia, espera e recolhimento com uma entrada nova durante a fisgada. Cada sucesso registrou uma recompensa. [Vara](04_vara.png) · [Linha e boia](05_boias.png) |

O ensaio observou 200 casos gráficos e 3.720 recortes. O ensaio sequencial sem janela repetiu os 188 casos diurnos. O teste por toque da história partiu da abertura, salvou no segundo piso da Aurora, retomou a partida e voltou pela escadaria. [Dados por caso](matriz.json) · [Teste de campo](../../../tests/test_e2_field_tool_profiles.gd) · [Rota por toque](../../../tests/test_e2_touch_story.gd)

A captura noturna espera uma janela de linha de visão quando a rota do inseto cruza um obstáculo. As posições, espécies e colisões vêm dos mapas. Os grupos são selecionáveis com `--pickaxe`, `--copper`, `--net`, `--net-night` ou `--rod`, em dados isolados do Godot. A evolução do voo e das espécies de insetos pertence ao BL-043.

Esta prova encerra a revisão das ferramentas da fatia com os ajustes já integrados na enxada e na rega. A sessão de uma pessoa e o parecer artístico da rota completa estão em BL-022.03 e BL-022.04, na E7. [Enxada](../e2_bl02101_enxada01/README.md) · [Rega](../e2_bl02101_rega01/README.md) · [Revisão da fatia](../e2_bl022_revisao01/README.md)
