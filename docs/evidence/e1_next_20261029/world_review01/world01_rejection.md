# Tentativa World01 retida

29/10/2026. A execução de `tests/test_dungeon_floor_view.gd` pelo Godot 4.7.2 retornou código 0 e escreveu `1442 checks, 0 failures`. **Esse relatório é inválido como aprovação.** O console da ferramenta registrou falha de compilação antes de concluir os controles World; o relatório não tem recibos de arquivo e não executou os 44 passos de movimento esperados.

O resultado completo do console permaneceu na conversa. Os trechos abaixo são transcrição do resultado da ferramenta, não um arquivo nativo de stdout recuperado posteriormente:

```text
SCRIPT ERROR: Compile Error: Identifier not found: Game
   at: GDScript::reload (res://scripts/world.gd:66)
SCRIPT ERROR: Compile Error: Failed to compile depended scripts.
   at: GDScript::reload (res://tests/test_dungeon_floor_view.gd:0)
ERROR: Failed to load script "res://tests/test_dungeon_floor_view.gd" with error "Compilation failed".
SCRIPT ERROR: Invalid call. Nonexistent function 'new' in base 'GDScript'.
   at: _world (res://tests/test_dungeon_floor_view.gd:187)
SCRIPT ERROR: Invalid access to property or key 'navigation' on a base object of type 'Nil'.
   at: _assert_cells (res://tests/test_dungeon_floor_view.gd:206)
SCRIPT ERROR: Invalid call. Nonexistent function 'walkable' in base 'Nil'.
   at: _test_v2 (res://tests/test_dungeon_floor_view.gd:124)
Dungeon floor view: 1442 checks, 0 failures
```

[Fonte executada retida](test_world01_rejected.gd.txt) e [relatório inválido preservado](world01_rejected_report.json). A causa foi o `preload` estático do World no startup `--script`, antes da resolução do autoload Game. O teste sucessor carrega o mesmo World dentro de `_world`, após inicializar os autoloads. Nenhum código de produção ou asserção foi alterado para corrigir esse preparo. A execução World02 concluiu 1585 verificações, 18 casos V1 e 44 passos do `move_actor`, com [console literal sem erros](world02_console.txt). Apenas World02 sustenta esse aceite.
