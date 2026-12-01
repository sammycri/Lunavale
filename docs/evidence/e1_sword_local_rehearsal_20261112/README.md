# Ensaio da espada pela cena normal

O perfil preparado tem as mesmas oito vistas, quatro níveis, poses, lâminas e formas de contato usadas na campanha privada. Somente os campos necessários para o seletor de produção mudam no perfil do ensaio. O [recibo das fontes](source_receipt02.json) fixa esses bytes, o Main que inclui o layout, a rede 03 e a bancada.

A bancada abre a cena normal, usa os apontadores de produção e exige que o próprio Main selecione espada, rede, vara e layout. Ela verifica pesca, troca entre ações, pausa durante a rede, registro de inseto e dois sentidos de espada. O save é próprio do ensaio. O primeiro rascunho foi retido por retirar uma referência do próprio teste. O [sucessor](scene_native02.json) passou os sete cenários, com 266 verificações sem janela, 308 gráficas e 10 originais. Main, adaptador de toque e ausência do seletor ativo da espada foram restaurados.

Para repetir, gere as fontes com `python -B docs/evidence/e1_sword_local_rehearsal_20261112/prepare_scene_rehearsal01.py`, copie `test_sword_normal_scene_rehearsal02.gd.txt` para `tests/test_sword_normal_scene_rehearsal02.gd` e execute `rehearse_scene_sword01.py` com o Godot de console e uma pasta nova em `res://test-results/`. Use `--recover` somente depois de confirmar que os processos da transação interrompida encerraram.

A prova é focal. A campanha pela seleção normal e a bateria integral da combinação seguem pendentes.
