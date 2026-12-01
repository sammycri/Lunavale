# Decisão de aterrissagem da água no Main candidato

30/10/2026. O ensaio nativo puro passou331 controles e registrou32 divergências em72 posições: o ponto visual Q25 pode ficar fora da célula capturada. Não houve Main, ação, movimento ou mudança de fonte nesse ensaio. O relatório original é `res://test-results/e1_watering_target_cells_20261030/headless01/native/report01.json`, SHA-256 `78395c19ee51f005debdf7c42640ed63891d5d882acd9dae7c7956773b2ae4de`.

O Main privado terá uma aterrissagem própria para o **fluxo de água**, calculada somente da célula imutável e do ponto visual capturado. Cada componente de `work_point` será limitado ao intervalo `[cell * 32 + 1, cell * 32 + 31]`. A margem de um pixel mantém o ponto dentro do bloco após a rasterização. O ponto já seguro permanece literal. A escolha da posição mais próxima evita transformar todo gesto numa corrente longa até o centro do bloco.

Esse ajuste pertence à apresentação da água. `WorkIntent`, seleção, alcance, origem, corpo, mãos, ferramenta rígida, evento210ms, duração420ms, custos, recompensas e a posição nativa do solo molhado não mudam. Não se consulta ocupante, planta, alpha, minério ou parede para escolher a aterrissagem. A célula não é recalculada pelo mouse, câmera, slot ou tier depois do início.

O `contact_expected` canônico do Source02 continua sendo Q25 e deve aparecer separado no relatório. O adaptador do Main expõe `flow_landing_world`, sua célula e o deslocamento visual correspondente. A projeção deve usar o mesmo referencial do corpo/cenário; se o deslocamento é zero, a apresentação aprovada fica literal. Clocks, padrão das gotas, ordem frontal/distante e tint do herói são preservados. Não sobrescrever o perfil644c ou as93PNG aceitas para obter esse resultado.

O cálculo contrafactual em `coordination_clamp_analysis01.json` mostra72 aterrissagens dentro da célula e24 pontos inalterados; ainda não é execução da solução. Antes do gate Main, o adaptador real deve repetir o diagnóstico72 e demonstrar que corpo/equipamento/fontes não mudam. Capturas no mundo devem incluir bordas/diagonais antes problemáticas, oclusão N e o mesmo solo após um passo real. O custo e o efeito único continuam verificados pela matriz288/48 autorizada.

Esta decisão libera somente a autoria privada dessa apresentação. Não publica Water32, não altera a mineração e não encerra E1.
