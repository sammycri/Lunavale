# Piloto Main cobre 2×2 — fonte funcional 01

Fonte nova: `tests/test_copper_large_main_flow.gd`. O teste Save5 aceito permanece literal no projeto e em `accepted_save5_main_source01.gd.txt`. Nenhum motor foi executado pelo autor. O recibo `source_handoff01.json` fixa as fontes e distingue preparação de execução.

O gate geométrico predecessor foi executado pela coordenação: geometry02, 153 verificações, cinco mapeamentos e nenhuma falha; revisão independente de 68 verificações sem falhas. A tentativa geometry01 reprovada e o diagnóstico nativo de borda permanecem preservados. Nada disso aprova contato visual no Main.

O novo cenário mantém os métodos de gesto, energia, recompensa, navegação, salvar e destruição da base. Altera a montagem para Main normal com o kit real e aplica explicitamente as duas artes de cobre. Cada uma das três cenas recebe novamente o pacote de revisão; esse pacote não é salvo nem migrado pelo Save5.

O percurso acrescenta uma terceira cena/Continuar após a quebra. Confere o estado removido, inventário e XP sem recompensa duplicada, mantém as quatro células livres, percorre essas células com entradas reais e usa a picareta publicada em uma célula vazia. Não move atores, alvos ou inimigos por atribuição, não injeta dano, não retira inimigos, nem fornece energia/vida especial. A transição pública para a mina usa o spawn verdadeiro, mas é uma condição controlada de entrada, não um teste de descoberta da porta.

A sessão usa progresso e preferências próprios, retidos como evidência. Restaura somente o desvio de save que ela criou. A saída deve ser uma pasta nova sob `res://test-results/`.

Próximo passo: revisão independente da fonte e execução headless pela coordenação. Capturas serão um sibling posterior apenas se esse gate passar. Esta fonte não contém captura e não certifica contato, faísca, profundidade, qualidade visual, plataformas ou desempenho. Não publica arte nem altera o gerador padrão.

## Execução Main01 e fonte sucessora02

A coordenação executou d642: 364 verificações, quatro gestos, três cenas e nenhuma falha. A fonte executada e seu relatório/recibo/console foram preservados como `source_executed_main01_d642.gd.txt` e `executed_main01_*`. A revisão identificou uma lacuna de evidência: snapshots de publicação iguais não demonstravam a família efetivamente capturada pelo gesto. Não foi demonstrado defeito de runtime.

A sucessora02 exige a publicação habilitada/válida e seu caminho/SHA exatos em cada cena; após cada Espaço exige a família ativa e fixa identidade, direção, intenção/tier, fontes e cronograma de 475 ms com contato de 140/190 ms. O recibo `source_handoff02_active_family.json` distingue esse preparo do resultado anterior. A nova execução ainda cabe à coordenação.

A proposta ac28 não foi executada. A revisão da coordenação encontrou o pin do perfil colocado por engano em `_neighbors`; a sucessora84f2 move somente essa linha para `_hashes`, preservando vizinhos como entidades. A proposta ac28 permanece literal em `source_proposed_main02_ac28_not_executed.gd.txt`; o recibo vigente é `source_handoff03_pin_placement.json`.
