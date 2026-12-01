# BL-019.02 — Meia-lua da espada e baús da Aurora

Em 23/11/2026, o diagnóstico reproduziu a diferença entre contato inicial e segundo golpe. Consultou o perfil publicado da espada inicial e mediu um slime alinhado ao golpe de 34 a 54 px, com avanço de 1 px por caso. Depois de aplicar o recuo de 12 px ao alvo, 54 casos perderam o segundo contato. Ao leste, a falha ocorreu de 35 a 46 px. O perfil anterior usava cápsulas de tamanhos, ângulos e alcances distintos.

A prévia E2 usa um único contorno côncavo com alcance externo de 58 px, rotacionado em incrementos de 45°. O desenho e o teste de dano compartilham esse contorno. A verificação de parede e a deduplicação por inimigo continuam no mesmo caminho da ação. Os quatro tiers mantêm a arma e a pose do catálogo, com a mesma região de contato. O slime tem antecipação, salto e recuperação com poses e deformação graduais. [Contorno e interseção](../../../scripts/vertical_slice_sword_crescent.gd) · [Slime](../../../scripts/vertical_slice_slime.gd)

| Direção | Contato da espada inicial | Direção | Contato da espada inicial |
| --- | --- | --- | --- |
| Leste | [E](contato_right.png) | Oeste | [O](contato_left.png) |
| Sudeste | [SE](contato_down_right.png) | Noroeste | [NO](contato_up_left.png) |
| Sul | [S](contato_down.png) | Norte | [N](contato_up.png) |
| Sudoeste | [SO](contato_down_left.png) | Nordeste | [NE](contato_up_right.png) |

O ensaio da espada entrou pela rota normal e caminhou a uma sala gerada. Posicionou um slime de teste com vida suficiente para medir dois golpes consecutivos. Em cada combinação de oito direções e quatro tiers, manteve o herói parado entre os dois ataques, conferiu o recuo padrão de 12 px e verificou um pagamento de dano por golpe. Os controles de parede e retaguarda ficaram sem dano. A incursão separada usou esquiva, contato, coleta, uma luta com inimigo gerado sem reposicionamento e descida. A história integrada passou com teclado e toque simulado. [Matriz de combate](../../../tests/test_e2_sword_crescent.gd) · [Incursão](../../../tests/test_e2_mine_incursion.gd) · [História](../../../tests/test_e2_opening_story.gd) · [Toque](../../../tests/test_e2_touch_story.gd)

O desenho de três faixas era o fallback dos baús da mina fora do primeiro piso da prévia. O perfil novo reutiliza o sprite de baú com tom apropriado para a mina e mantém a abertura. O ensaio abriu baús nos pisos 1 e 2. Cada um entregou uma relíquia, um ensopado e 30 ouros uma única vez. [Baú junto à descida](11_bau_ao_lado_da_escada.png) · [Baú do segundo piso](12_bau_segundo_piso.png)

[Antecipação do slime](01_ameaca.png) · [Salto](03_salto.png) · [Recuperação após a esquiva](02_esquiva_recuperacao.png)
