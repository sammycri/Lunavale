# Semear S — sucessor Main03

Preserva01 e02 integralmente. O segundo ensaio confirmou a regra já encontrada nas sondas norte: carregar uma subclasse de Main com `preload` global pode compilá-la antes do registro do autoloadGame. O primeiro erro é `Identifier not found: Game` emMain190; os errosNil posteriores são consequência de continuar uma inicialização inválida. A coordenação interrompeu apenas esse processo; log e record02 permanecem fixados.

O sucessor03 usa caminhoString para a subclasse. Em `_run.call_deferred`, verifica primeiro queGame existe, depois `load`,Script não nulo e `can_instantiate` antes de `new`. Verifica instânciaNode2D e os componentesworld/UI/art/music/body antes de criar o driver. Em falha, registra aborto exclusivo de setup, libera a cena/áudio se necessário, restaura o override privado da própria sessão e encerra com falha, sem seguir para uma cascata de casos inválidos.

Helper de corpo e subclasse Main continuam01 literais. Todas as funções de gestos, energia, tempo, espécie, guardas e comparação de save permanecem byte a byte iguais ao02; do ponto em que o driver é criado até o fim do arquivo, o código também é igual. Nenhuma alteração de Core, Main/Game normais, arte, dado ou gameplay. `Main02_to03.diff.txt` e `repair03_receipt.json` registram a mudança de setup e a revisão estática.

Não executei Godot nem confirmei compilação. O freeze03 conserva todos os pins02 e acrescenta sucessor/evidências, sem apagar os predecessores.

```
--path . --headless --script res://tests/test_seed_south_current03.gd -- --evidence-root=res://test-results/e1_seed_s_current_20261030/headless03/native
--path . --script res://tests/test_seed_south_current03.gd -- --capture --evidence-root=res://test-results/e1_seed_s_current_20261030/gpu03/native
```

Execução central após a fila atual.24 casos, sete guardas e oito capturas60Hz continuam pendentes; não há publicação de semente ou aprovação da família de oito vistas.
