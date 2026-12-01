# Ações de ferramentas e contato

**Registro histórico:** houve migração posterior para equipamento separado do corpo. Os bugs relatados no uso normal permanecem abertos em BL-003/007/011 do [backlog único](21_backlog_producao.md). Não usar esta descrição antiga de poses incorporadas como contrato para novos lotes; a ação precisa corresponder à família da ferramenta, ao alvo e ao contato reais.

Enxada, picareta e regador usam seis poses próprias em cada uma das quatro direções. O ciclo leva 0,42 segundo: preparação, antecipação, ferramenta erguida, contato, recuperação e retorno. A alteração do solo, irrigação ou dano ao minério ocorre aos 0,21 segundo, no início da quarta pose. A espada mantém seu ciclo separado de 0,34 segundo e contato aos 0,12 segundo.

A direção fica registrada ao iniciar a ação. O personagem permanece parado até a recuperação terminar; trocar a ferramenta selecionada nesse intervalo não altera a ação comprometida. Menus pausam o relógio da animação e seu efeito pendente. Trocar de mapa, voltar ao início ou cancelar a ação descarta o efeito pendente. O desenho prioriza a espada, depois a ferramenta ativa e finalmente a movimentação normal.

Os custos e resultados continuam os mesmos: cada golpe de mineração custa quatro energias; dano e minério aparecem somente no contato. Cultivar ou regar chama a regra econômica existente no contato, por três energias. Plantar e colher uma planta madura continuam usando a ação direta existente. O som de colheita fica reservado à colheita; preparar e regar usam o som de ação.

`tests/test_integration.gd` verifica solo intacto antes do contato, pausa, imobilidade, troca de ferramenta durante a ação, custo, irrigação, mineração em dois golpes e descarte de efeitos ao sair do mapa. O controlador de campanha espera a recuperação entre ações e continua obtendo recursos por comandos reais, sem modificar inventário ou objetivos diretamente.

Criaturas terrestres avançam o ciclo de caminhada somente quando sua posição muda. Preparação de ataque e bloqueio pela colisão usam a pose parada; o morcego continua batendo as asas enquanto paira. Essa distinção é visual e preserva os tempos e regras de combate.
