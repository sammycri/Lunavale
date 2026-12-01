# BL-030 — Lume acompanha a exploração

Na prévia E3, o felino da Casa das Marés ganha marcha, repouso e farejo. O pelo cinza-azulado segue a descrição da bíblia do jogo. A escala mantém Lume menor que o personagem. As 18 poses usam três vistas desenhadas, com o oeste espelhado, e um ponto de apoio comum. A marcha avança pela distância realmente percorrida. [Atlas nativo](../../../assets/art/e3_lume/lume_motion01.png), [fonte e prompt do ImageGen integrado](../../../assets/art/e3_lume/lume_motion01.provenance.json)

Lume acompanha o jogador depois da adoção e percorre caminhos com a mesma verificação de colisão do mapa. Sua posição não bloqueia portas, caminhos nem interações. Pela cesta na Casa das Marés, o jogador pode deixar Lume em casa ou chamá-lo de volta. A escolha sobrevive a Salvar e Continuar. Lume fica fora das incursões da mina. [Movimento e desenho](../../../scripts/e3_lume.gd)

No Brejo Manso, Lume se aproxima do musgo revolvido, baixa a cabeça e indica o ponto no chão. O jogador examina a pista para recolher uma relíquia. Também funciona sem adotar Lume. A relíquia é opcional, e seu recibo preserva a coleta única. O selo narrativo e os requisitos da adoção continuam ligados à Casa das Marés.

| Cena | Evidência |
| --- | --- |
| Lume perto da cesta após a escolha de ficar | [Casa das Marés](01_perto_da_cesta.png) |
| Lume percorre a trilha com o jogador | [Brejo](02_na_passarela.png) |
| A pose de farejo marca o musgo | [Farejo](03_farejando.png) |
| O jogador recolhe a relíquia em pessoa | [Coleta](04_reliquia_recolhida.png) |

## Verificação

O [percurso com controles](percurso_grafico.txt) prepara a vitória e os materiais da adoção, passa pelo batente, escolhe ficar e retoma após salvar. Depois chama Lume, caminha pelo Brejo, observa o farejo, recolhe a relíquia e recarrega para confirmar um único item. O [percurso sem Lume](percurso_sem_pet.txt) confirma que a mesma pista continua acessível. A [amostra](amostra_brejo_e_atlas.txt) valida 18 quadros com apoio comum e o acesso aos dois pontos da pista em 336 combinações de dia e semente. [Percurso sem janela](percurso_sem_janela.txt), [regressão da adoção e da casa](regressao_casa.txt), [regressão E2](regressao_e2.txt)

