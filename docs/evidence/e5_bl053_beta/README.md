# BL-053 · Candidata 0.8.0-beta.1

Sammy aprovou `0.8.0-beta.1` em 24/11/2026. O aceite conclui o BL-053 e encerra a E5 com os seis cartões concluídos.

A candidata da E5 é a versão-fonte solo de Lunavale. A campanha da expansão abrange os 18 capítulos, a Mina da Aurora, o Abismo, os santuários e os sistemas de vida livre integrados nas etapas anteriores. A identificação está no projeto Godot. [Projeto](../../../project.godot) · [Escopo e dependências](../../21_backlog_producao.md#bl-053-encerrar-a-beta-e-congelar-o-conteúdo-da-entrega)

O registro de integridade identifica os pontos de entrada, os controladores das ferramentas e os atlas de animação verificados para esta publicação. [Hashes SHA-256](fontes.json)

Na pasta principal de Lunavale, `./tools/play.ps1 -E3Preview` abre a versão atual da campanha. O comando `./tools/play.ps1 -E5Playtest campanha-a` abre a mesma campanha em um perfil de progresso isolado. [Perfis da E5](../e5_bl048_sessions/README.md)

## Revisão da candidata

- Enxada, sementes, regador, picareta, vara e rede usam norte, sul, leste e oeste por padrão nos dois fluxos de jogo. Caminhada, corrida e mira usam oito direções. Os dois lotes gráficos da picareta, com 224 ações, passaram antes da ativação. Os testes de seleção padrão passaram no jogo normal e na expansão. [Matriz gráfica, ativações e vídeos](../e5_bl049_pickaxe_matrix/README.md)
- As regressões de ferramentas passaram nas oito entradas para cultivo, pesca e rede no jogo normal e na expansão, incluindo o gesto livre de picareta. O teste integrado de toque passou em 84 verificações, com 180 eventos. [Entrada e ferramentas](../../../tests/test_e5_cardinal_actions.gd) · [Toque](../../../tests/test_touch_input_flow.gd)
- A enxada passou 112 ações em posições e materiais diferentes. A abertura da E2 passou 36 ações com canteiro e solo vazio. [Enxada](../../../tests/test_e5_hoe_projection.gd) · [Abertura E2](../../../tests/test_e2_farm_tool_profiles.gd)
- Os quatro perfis da E5 passaram por Nova história e Continuar na versão identificada. Cada sessão gravou e reabriu seu próprio progresso e preferências. [Teste dos perfis](../../../tests/test_e5_playtest_slots.gd)
- O teste de combate e salvamento periódico passou com as poses finais. O Save5 passou 180 verificações isoladas. [Combate e recuperação](../e5_bl052_resilience/README.md)
- Os dois percursos da `0.8.0-beta.1` partiram de Nova história, passaram pelos 18 capítulos e chegaram ao Abismo usando a seleção padrão das ferramentas. A ordem principal registrou 63.285 quadros e 61.878 eventos. A alternativa registrou 67.181 quadros e 61.640 eventos. Os dois processos terminaram com sucesso. [Registro dos percursos](campanha.txt)

## Revisões pendentes

O BL-054 e o BL-055 tratam da validação dos pacotes e dos aparelhos. A Godot indicou risco de alguns retratos e atlas de moradores carregados diretamente como PNG faltarem em pacotes exportados. O reteste de arte em execução está nos dois cartões da E6.

As sessões humanas de campanha, vida livre e acessibilidade estão no BL-048.01, na E7.
