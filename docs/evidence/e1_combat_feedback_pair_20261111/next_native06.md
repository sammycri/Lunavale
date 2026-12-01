# BL-011.04 — Próximos ensaios do feedback em combate

O [sucessor 03](handoff03.md) exige o Main publicado `514a4e22` com os dois ponteiros ativos. A prova com dois inimigos reprovou uma cifra na silhueta do morcego, no repouso do caso leste. O 04 passou CPU e GPU após reservar as silhuetas dos dois inimigos antes da primeira barra. O resultado preservou as duas rotas, os oito originais e a mesma transação de dano.

O ensaio letal do 04 encontrou uma barra que desaparecia parcialmente atrás da pedra e uma diferença de cor do oráculo. O 05 reservou a pedra e recuperou os 144 pixels da barra. A distância entre a barra e o morcego chegou a 29,15 px. A cifra dos dois ensaios aparece com 25 pixels de preenchimento na cor composta `ebd79a`. [Diagnóstico com os hashes dos oito originais](lethal_depth_diagnosis01.json).

O 06 mantém o cálculo de posição e passa a desenhar as barras depois da ordenação dos objetos, dentro do mesmo canvas e sob a mesma cor da mina. A bancada confere uma emissão por identidade e recusa uma barra sem posição válida. Usa margem de um nível por canal para verificar o preenchimento da cifra composta.

| Arquivo a ativar a partir de `.gd.txt` | SHA-256 |
| --- | --- |
| `scripts/review/main_sword_feedback_bar_layer01.gd` | `8f1b67d667a0f297e6cadab6a4c9dd8744e6615fc76cb1777737cb9aa7a3db98` |
| `tests/test_combat_feedback_layout02_pair06.gd` | `33632eccc00d0ef6adced43c7b6a819e8ac4bf187add82136b4b2ceb3da04f46` |
| `tests/test_combat_feedback_layout02_edge_touch02.gd` | `8c012f262b6375a93a67cd36f57aeaf20802294a001f53f93278b1640350bcdb` |

A bancada 06 depende do 04 ativo. Rodar headless e GPU em saídas novas com o mesmo wrapper, selecionando `res://tests/test_combat_feedback_layout02_pair06.gd` e argumentos `-- --only-60 --lethal`. A prova deve manter a mina, mostrar os quatro originais e conservar o único recibo do slime gerado. Rodar também sem `--lethal` para repetir as duas rotas não letais.

Após validar 06, rodar `res://tests/test_combat_feedback_layout02_edge_touch02.gd` com `-- --only-60`. A bancada espera dois casos e nove originais. O primeiro inclui uma silhueta cortada pela área segura e um controle totalmente fora do viewport. O segundo usa eventos simultâneos de joystick e Usar, verifica a reserva dos controles exibidos e a liberação de movimento na pausa. A prova de toque é do viewport de ensaio.
