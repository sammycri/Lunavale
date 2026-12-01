# Save5/V2 — harness de integração no Main normal

29/10/2026. Fonte nova para a coordenação executar após integrar Save5/V2 na worktree isolada. **Este agente não executou Godot; não há PASS de sintaxe do motor, runtime, arquivo de jogo ou arte neste handoff.**

[Teste novo](../../../../tests/test_dungeon_save5_main_flow.gd), [handoff de fonte](handoff01.json). Não estende fixtures de revisão, não injeta família de animação e não altera scripts normais, save pessoal ou backlog. O teste instancia `scenes/main.tscn` e usa `tests/real_input_driver.gd` para título/prólogo, caminhada, hotbar, Espaço, Pausa/Salvar e título/Continuar.

## Fluxo esperado

1. Namespace `user://dungeon_save5_main_<pid>_<ticks>` exclusivo, sem override preexistente. A cena normal inicia Nova história pelo título e fecha o prólogo por input. Semente 81427/dia1/equipamento inicial são os defaults reais, não fixtures de progressão.
2. `Game.select_dungeon_generation(2,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)],false)` antes do primeiro piso. Esta opção explícita não muda a seleção default do jogo.
3. `Main.set_region("mine",Vector2.ZERO,false,1,false)` como entrada pública controlada; ZERO usa o spawn verdadeiro do gerador. Não se alega descoberta, desbloqueio ou percurso pelos portais. `World.data` deve ser literalmente a saída canônica de `Dispatch.generate(2,"82424",1,false,...)`. Inimigos e baús completos também precisam ser instanciados pela projeção normal.
4. Escolher uma entidade `copper/2x2` realmente gerada, com dois acessos exteriores navegáveis para células ocupadas distintas. O Driver planeja pelo terreno/colisão e anda até a célula exterior; um passo real de direção seleciona o vizinho inteiro. Nenhum ID/HP/ator/minério é inventado, movido ou removido pelo harness.
5. Espaço com picareta inicial: HP compartilhado 2→1; um único débito4, sem cobre ou XP. Um ledger independente calcula a regeneração normal **antes de cada update**, sem desligar repouso/fome/buff ou fixar energia.
6. Pausa/Salvar pelo UI real grava Save5; conservar cópia literal desse arquivo no diretório de evidência. Destruir Main/áudio, instanciar novamente a cena normal e escolher Continuar pelo título. Confirmar arquivo de leitura intacto, layout/namespace idênticos, posição alcançada, inventário/skills e HP1 no Game e World reconstruído.
7. Caminhar até outro acesso/célula do mesmo 2×2, Espaço: HP1→0, um cobre e +8XP de mineração uma vez. Todas as outras entidades de recurso continuam intactas. As quatro células ficam livres no AStar e na colisão real.
8. Outro Espaço na célula removida executa gesto vazio sem novo custo/loot/XP. Em seguida, o Driver atravessa as quatro células liberadas e salva o estado removido pela Pausa.

## Contratos esperados da integração da coordenação

- `Game.select_dungeon_generation` retorna `{valid,reason_code}` e aceita capacidades/tamanhos somente antes do primeiro piso. O teste falha explicitamente se a API ainda não existir.
- `World.data` mantém o V2 canônico sem acrescentar campos V1 `cell`. `World` consome o resultado validado de `Game.prepare_dungeon_floor`; `Main` consome a projeção completa de `world.dungeon_view.enemies`, não `e.cell` no layout V2.
- `Game.current_dungeon_namespace/get_resource_hp/removed` conservam a autoridade de uma entidade/HP. Save5 e Continue devem reconstruir essa semântica pelo arquivo real.
- A posição já é sincronizada por `Main._process`; o teste verifica esse fato antes de salvar. Não existe nem foi inventado um `sync_save_position`. Pausa/Salvar usa o `Main.save_manually → Game.save_game` atual.

## Fixtures e limites explícitos

`Main.mineral_profile_fixture=true` e `ResourceGeometry.use_legacy_fixture()` selecionam a geometria legada declarada. Não existe PNG de cobre2×2 fornecida; não é aceite do catálogo mineral, composição, faísca, gesto ou contato óptico. A mineração publicada continua sendo carregada pelo Main normal e seu status deve permanecer idêntico ao reabrir.

Todos os inimigos ficam ativos sob o `Main.update_enemies/hurt` original. Não há clearing, override, congelamento, god mode, ajuste de HP/energia nem morte injetada. Se a caminhada ou o gesto morrer/atravessar um portal e interromper o piso, o teste falha e conserva a evidência; não corrige isso apagando inimigos.

O Driver usa eventos de viewport e `_process` manual em 60 updates/s. É teste funcional controlado, sem validação de foco físico, desempenho, aparelho ou experiência humana. A reabertura é de cena no mesmo processo do motor, com `Continue → Game.load_game` lendo JSON; não é reboot de processo/OS. Matriz de migração V4 e recompensas pendentes/capacidade têm testes separados.

`--evidence-root=res://test-results/<pasta-nova>` é a única opção. O teste preserva `report01.json`, `save_partial.json`, `save_removed.json`, traces das duas cenas, custo por update, fontes antes/depois e os arquivos exclusivos de progresso para inspeção da coordenação. O override é restaurado e o áudio é liberado; os arquivos pessoais não são lidos/limpos. Nenhuma exportação ou geração de arte.

Guardas estáticos locais conferiram loader normal e ausência de atribuição ao ator/HP/energia/equipamento, limpeza de roster ou factory de família. Esse check não é parser GDScript: a execução de sintaxe e do teste permanece da coordenação.
