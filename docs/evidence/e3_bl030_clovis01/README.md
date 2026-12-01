# BL-030 — Clóvis lê os condutos do Núcleo Azul

Na prévia E3, o jogador pode combinar a inspeção com Clóvis na oficina depois do reparo e do primeiro diálogo. Clóvis espera junto à Raiz-Mãe quando o guardião do piso 12 repousa e a comunidade reúne seus sinais. A conversa oferece os condutos que ainda precisam de ligação. Clóvis percorre o chão livre até o encaixe escolhido e projeta uma leitura sobre sua linha de cobre. A fala descreve o sinal que passa ali e identifica o encaixe numerado.

| Cena | Evidência |
| --- | --- |
| Conversa na oficina e convite explícito | [Convite](01_convite_na_oficina.png) |
| Clóvis caminha até o conduto escolhido | [Movimento](02_seguindo_o_cobre.png) |
| Clóvis descreve o Vínculo e indica o encaixe 3 | [Leitura](03_leitura_do_vinculo.png) |
| Clóvis volta à rotina depois de ser dispensado | [Oficina](04_volta_a_oficina.png) |

A leitura não conecta o dispositivo. O jogador usa os encaixes em qualquer ordem e confirma a estabilização em pessoa. O acompanhante não ocupa a área de interação ou cria colisão física. O save registra o convite e a escolha. Ao continuar, Clóvis retoma a inspeção desde a raiz e mantém o ponto de retorno à oficina. Dispensar a ajuda preserva as ligações já feitas. [Posicionamento, movimento e projeção](../../../scripts/e3_clovis_core_guide.gd)

O [percurso com controles](percurso_grafico.txt) prepara os materiais e o elevador, faz o reparo na oficina, testa as duas travas do Núcleo e verifica o convite, a seleção, a caminhada, a leitura, a recarga e o retorno. O teste usa o registro da vitória para isolar os condutos, cujo confronto é tratado em BL-038. O jogador liga os três condutos e estabiliza a raiz, com as quantidades da mochila preservadas. [Percurso sem janela](percurso_sem_janela.txt), [teste integrado](../../../tests/test_e3_exteriors.gd)

A [amostra geométrica](../../../tests/test_clovis_core_guide_placement.gd) percorre três encaixes em 256 sementes V1 e confere a chegada, a distância e a visão livre desde o ponto de leitura. [Resultado da amostra](amostra_posicoes.txt), [Regressão do Núcleo sem acompanhante](regressao_nucleo.txt), [regressão do reparo e da rotina](regressao_oficina.txt)

