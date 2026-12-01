# Cobre03b — observação de aproximação natural

21/10/2026. **Defeito de usabilidade observado:** caminhar pela frente até a base impedir o avanço deixa o personagem perto demais para acertar o contato canônico. O gesto acontece, mas o minério não recebe dano. Esta tomada não é um PASS de contato e não autoriza fechar kit/ação.

Usei a mesma calibração do piloto03b: spawn declarado `(720,25;720,25)`, minério em `(800,700)`, perfil candidato apenas em memória e outros três perfis normais. Após título/prólogo por teclado, o ator caminhou até um ponto comum ao sul `(800,740)` e manteve **W** até a base barrá-lo. Soltou o movimento e usou **Espaço uma vez**, sem recuar, ajustar posição/facing, calcular uma origem Q válida ou usar autoaim.

| Observação | Resultado real |
| --- | --- |
| Posição parada pela base | `(799,9379;705,0499)` |
| Direção | UP, vinda da caminhada |
| Preview antes/durante o golpe | vazio |
| Recusa geométrica | `surface_out_of_reach` |
| HP | 3→3 |
| Energia | 100→100 |
| Cobre / XP | nenhum |
| Recuperação | gesto termina e volta ao idle, sem deslocar o ator |

O golpe sul válido do dossiê anterior partia de y722,1891, **17,1392 pixels mais distante**. Seu Q de solo ficava em y697,1891 e o centro da cabeça física em y685,1891, dentro da face. Na aproximação natural, Q fica em y680,0499 e o centro físico em y668,0499. A face está entre y683,2143 e y686,5714; mesmo incluindo a meia-extensão de 2 pixels, sobra uma lacuna vertical de aproximadamente 13,1644 pixels. A recusa geométrica está coerente com o solver; o problema observado é a relação entre aproximação intuitiva e contato permitido.

[Comparação nativa com a aproximação válida anterior](comparison_1x.png), [detalhe 3× dos mesmos pixels do contato natural](natural_contact_detail_3x.png), [filme integral](review.mp4). O corpo encobre a região da rocha nessa proximidade; a parte metálica legível da ferramenta legada sobressai acima/atrás da cabeça, sem leitura de ponta tocando a face mineral. Não foi atribuída uma medida autoral de working_edge a esse sprite legado. Seu encaixe visual é um problema separado da recusa física registrada, não um motivo para fingir que o golpe acertou.

A sessão tem 260 updates a 144 Hz simulados, 54 quadros/30 fps, 4 stills e 14 eventos. Headless e GPU chegaram aos mesmos estados/posições. Não se testou outra direção, matriz, piso ou campanha. O waypoint inicial não é uma abordagem de face; nenhum helper analítico de aproximação foi usado. O harness **não contém expectativa de HP acertar/errar**, apenas verifica que a observação foi preparada e que o input iniciou o gesto.

`result.json`, `headless_result.json`, logs, 34 snapshots e `measurements.json` preservam a observação. Os 34 arquivos acompanhados coincidem antes/depois; não se declara estabilidade da árvore inteira. `review_observation.py` verifica a procedência e mede a comparação sem executar novamente o jogo. `index.json` é o índice desta conclusão; PNGs temporais brutos permanecem locais em `frames/`, ignorados pelo Git.

Não houve mudança de solver, distância 25, plano 12, volume, collider, catálogo, runtime ou teste normal, nem reposição para obter acerto. Main continua 6044c3ee; `project.godot` do usuário foi preservado. Save isolado removido e cena/áudio liberados. A evidência anterior demonstrava contato possível em origens planejadas; não demonstrava que a aproximação junto à base fosse utilizável. Esse limite está agora explícito para decisão da coordenação.
