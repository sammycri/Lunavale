# BL-038 — Primeiro lote de combate na Aurora

A prévia E3 aplica o salto anunciado e as poses de lodo da fatia vertical à Mina da Aurora inteira. A criatura indica a trajetória, fixa o alvo no início da preparação, salta, aterrissa e se recupera. A espada interrompe o salto durante uma reação ao golpe. A derrota mostra uma pose própria e produz uma recompensa recolhida por proximidade.

| Momento no piso 5 | Captura |
| --- | --- |
| Pose e área ocupada pelo salto | [Antecipação](01_antecipacao_piso_5.png) |
| Esquiva lateral e pouso | [Recuperação](02_recuperacao_piso_5.png) |
| Contato único à distância de ataque | [Dano](03_contato_piso_5.png) |
| Reação da criatura ao corte | [Golpe](04_reacao_piso_5.png) |
| Pose de derrota e recompensa no chão | [Queda](05_derrota_piso_5.png) |

O teste usa `--e3-preview --aurora-deep-slime` em progresso separado. Ele prepara o acesso ao elevador, vai ao piso 4, desce pela passagem física e isola um lodo real do piso 5 em uma área livre de perigos, com a vida original da criatura. Confere esquiva, dano único no trajeto, ausência de repetição durante a recuperação, derrota pela espada inicial, coleta física e retorno pela escadaria. [Percurso gráfico](percurso_grafico.txt), [percurso sem janela](percurso_sem_janela.txt), [teste integrado](../../../tests/test_e3_exteriors.gd)

A incursão E2 e as arenas dos pisos 4, 8 e 12 passaram nos retestes. As arenas confirmam espaço para esquivar, preparação, retirada e retorno por elevador. As novas animações e os padrões próprios de morcegos, autômatos e guardiões permanecem no BL-038. [Regressão da incursão](regressao_e2.txt), [regressão das arenas](regressao_arenas.txt)
