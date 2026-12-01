# S5 Main opt-in: fonte candidata01

Esta entrega integra as cinco poses S starter da fixture c3fc no Main de revisão R8, pelo helper AuthoredCyclePose7bb. A aceitação independente anterior (217/0) cobre o compositor da fonte; esta entrega ainda exige execução nativa e leitura visual das capturas em Main. Não publica arte nem alcance no jogo normal.

## Arquitetura

- `scripts/review/mining_s_cycle_source01.gd`: cache privado construído uma vez por instância. Confere fixture/helper/source pins, SHA de cada PNG e dimensões decodificadas, cria três texturas e cinco samples/equipamentos. Durante desenho não lê arquivos, não faz parse JSON e não cria texturas. Mantém a autoridade verificada para o helper.
- `tests/review_main_s5_authored_cycle01.gd`: deriva diretamente do Main R8. Duas substituições de apresentação usam a fonte completa: `draw_semantic_action` e `semantic_mining_layers`. Seletor usa o relógio da família nativa; cada pose passa pelo helper e por resolve/draw/world_partition normais. K4 não contém comandos de ferramenta.
- O guard exige herói, picareta, S, altura47, tier solicitado0, tier selecionado0 e tier capturado/intent0. Demais vistas, ações ou tiers chamam `super` literalmente. Não há troca visual por material de tier alto nem montagem só do K2.
- A conversão de nomes de chaves normaliza StringName→String sem eliminar campos ou trocar valores. O caso confirmado era `segments` do decode de equipamento; o compositor02 aceito permanece imutável.
- Nenhuma alteração em CoreMain, semantic renderer, helper7bb, profilefca2, publication, fonteRGBA, colisão, dano, rangeR8 ou FX. O efeito normal deslocado continua uma questão separada.

## Execução pela coordenação

Partir da pasta original do projeto. Apenas a coordenação executa Godot.

1. Headless completo: `--headless --path ORIGINAL --script res://tests/test_s5_authored_cycle_main01.gd -- --evidence-root=res://test-results/e1_s_authored_cycle_20261030/main_headless01/native`
2. GPU limitado a60Hz: `--path ORIGINAL --script res://tests/test_s5_authored_cycle_main01.gd -- --capture --only-60 --evidence-root=res://test-results/e1_s_authored_cycle_20261030/main_gpu60_01/native`

Os diretórios precisam ser novos. O teste guarda progresso em um namespace próprio, verifica ausência de outro proprietário, restaura o save_override e encerra Main/áudio pelo shutdown existente. Não exporta jogo.

## Matriz e limites de evidência

O teste completo abre nove sessões novas: centro R8 negado, primeira amostra elegível obtida caminhando, e primeira colisão natural com o cobre original2×2; cada condição roda gesto com delta fixo30/60/144. Navegação anterior ao gesto usa60Hz em todos os casos para manter a mesma posição real de comparação. Sem teleporte/ajuste de pose/alvo, sem inserir recursos, sem HP artificial, sem limpar inimigos.

Após tecla4 real, Space inicia o controlador oficial. Cada amostra confere relógio da família, frame corporal normal/V3 e chave do helper; pés/direção/tier/intent/pending congelados; contato único190ms; fim no primeiro passo que alcança475ms; HP−1/custo4 somente nas duas posições elegíveis; nenhum item/XP no golpe parcial; K4 sem ferramenta; repouso posterior sem resíduo. O percurso representativo de pausa/retomada ocorre antes do contato na condição elegível60Hz; os cancelamentos públicos de mapa e título ocorrem antes do contato após a última condição.

GPU só guarda os três casos60Hz (cerca de96 PNGs de viewport integral960×540). Traz contexto, cada passo do gesto e repouso posterior. Os registros do driver são passos de simulação fixa, não medição de FPS real nem filme em tempo real. O GIF da fonte480ms permanece apenas prévia quantizada; relógio real do fixture/controlador continua475/190.

Antes de qualquer aceitação, conferir execução sem erros, cache/SHAs antes/depois, leitura humana das cinco poses e transições, oclusão no minério e resíduos. Não interpretar esta fonte como aprovação do restante das vistas/tiers ou da faixa contínua R8. Nenhum motor foi executado pelo autor desta entrega.
