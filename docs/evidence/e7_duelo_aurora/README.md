# Duelo da Aurora e leitura da meia-lua

Na cena de distribuição, a meia-lua de contato cobria a parede sólida mesmo quando o lodo do outro lado estava protegido. No caso reproduzido, os pés do herói em `(352,212)` e do lodo em `(352,264)` estão em chão livre, com um quadro sólido entre eles. O efeito agora acompanha o espaço visível. A ligação com o contorno do golpe é a mesma em terreno aberto. [Comparativo do contato](parede-antes-e-depois.png) · [Código do efeito](../../../scripts/vertical_slice_sword_crescent.gd)

## Casos jogados

A sessão abre **Nova história** em um perfil descartável, concede a autorização inicial e o equipamento de combate como condições do ensaio e posiciona o início em Pedra Clara. A entrada pelos trilhos, a escolha da espada e os ataques usam os comandos normais do jogo. A primeira luta usa um lodo da planta original. A bancada então posiciona um lodo de 300 HP, mantendo movimento de contato e colisão reais para repetir as medições. [Ensaio em 640 × 360](../../../tests/test_e7_aurora_duel.gd) · [Detalhes da comparação anterior](../e7_comparativo_stardew/analise-por-sistema.md#combate-e-física-dos-inimigos)

| Situação | Resultado na distribuição |
| --- | --- |
| Lodo natural | Contatos a 42,8 e 35,7 px de distância, com 17 → 3 → 0 HP e 38 quadros entre os contatos. O jogador se aproximou novamente entre eles. [Fim do duelo](lodo-natural.png) |
| Lodo a 40 px | O primeiro golpe tira 14 HP e empurra para 52 px. O segundo, após a recuperação, acerta do mesmo ponto e empurra para 64 px. |
| Pressão durante a recuperação | Aos 333 ms, faltam cerca de 7 ms para liberar a ação. A pressão mantém energia, arco e HP. A próxima pressão, aos 350 ms, aciona o golpe. |
| Lodo a 60 px | O primeiro golpe tira 14 HP e empurra para 72 px. O segundo gesto passa no vazio com o custo de 5 de energia. |
| Parede atrás, a 40 px iniciais | A parede limita o recuo a 4 px. Ambos os golpes causam 14 de dano e o lodo continua em chão transitável. |
| Parede entre os corpos, a 52 px | O lodo conserva 300 HP e posição. A espada completa o próprio gesto com 5 de energia e sem faísca no alvo. |

## Correção e verificação

O efeito usa a projeção da meia-lua no chão. As amostras radiais param ao encontrar a colisão que o mundo usa para passagem, incluindo o corpo do ator. A renderização guarda o contorno resultante enquanto os pés, a direção e a revisão da planta são os mesmos. A resolução de cada golpe continua testando a posição atual do alvo e a linha de visão.

No caso da parede, a área desenhada caiu de 4.051,46 para 609,06 px². As posições, o dano, a cadência, o custo e o recuo tiveram o mesmo resultado nas duas execuções. O teste confirma o contorno inteiro no espaço aberto. A comparação mostra, à esquerda, o efeito integral anterior e, à direita, o recorte atual. As duas execuções registraram 320 eventos, nove amostras de combate e o mesmo quadro em repouso. As duas capturas vieram do Godot 4.7.2 em Xvfb privado, com janela e área lógica de 640 × 360. [Medições anteriores](antes.json) · [Medições com a correção](corrigido.json)

Passaram a incursão E2, a matriz de oito direções de mira e quatro níveis de espada, a gravação após o combate BL-052 e o duelo direcionado acima. A observação de quem joga continua em BL-022.03 e BL-034.01. [Incursão](../../../tests/test_e2_mine_incursion.gd) · [Matriz de combate](../../../tests/test_e2_sword_crescent.gd) · [Salvamento após combate](../../../tests/test_e5_combat_checkpoint.gd) · [Fatia](../../21_backlog_producao.md#bl-02203-observar-o-playtest-da-fatia) · [Abismo](../../21_backlog_producao.md#bl-03401-observar-variedade-e-escolhas-no-abismo)
