# Piloto privado E/W — neighbor8

Escopo fechado: apenas os centrosE/W preservados, seis casos headless (30/60/144) e doisGPU a60. Mesmos pés alcançados por entrada real, PAIR5/7, minério `ore:1:1:false:1`, HP2, seed81427/effective82424, starter0 e relógio475/140. Sem SW5, outra aproximação, outro tier, ajuste de posição ou execução da engine pelo autor.

O assessor novo é cópia do R2, retirando somente o termo corpo→célula²≤4 da admissão. A distância, gap, corpo e raio2 continuam como métricas comparativas, nunca regras de admissão. A nova regra é célula vizinha8 diferente da atual e igual ao pedido canônico. O ponteiro recusado não permite fallback silencioso. O schema de admissão novo é distinto.

O Main privado herda literalmente `review_main_r2_mining8_02`. Seu único override chama primeiro `super.r2_snapshot`; **valid** comprova integridade do contexto, não permissão espacial. Uma cápsula inválida/forjada é retornada sem reavaliar. Quando válida, a decisão neighbor8 usa exatamente o mesmo intent e o ponteiro congelado da cápsula original. O relatório mantém a decisãoR2 original recusada em `context_snapshot`, junto da nova decisão com outro schema; não renomeia uma recusa antiga como aceite. O binding nativoR2 permanece como cápsula fechada de contexto, com sequência, região, tier e origem preservados.

Não há override em begin_tool_action, mineração, seleção de ocupante, World, LOS/cantos ou resolução de dano/energia. O diagnóstico de pixels continua puro. Os golpes devem produzir HP2→1 e custo4 uma vez, coerentes com a célula capturada e a políticaFX nativa. O teste não exige usar uma sobreposição de pixels para autorizar dano.

O harness deriva do diagnóstico72/24 e limita somente direções/centros/rates e expectativa de admissão. Mantém as guardas antigas de contextoR2 como controles; adiciona unidades do assessor novo e recusa explícita de contexto inválido no wrapper. Uma guarda de ciclo de vida real após o último caso conserva cancelamento, ponteiro, slot, pausa, mapa e nova história, copiando somente o método genérico com o oracle de direção do clique já corrigido. Nenhuma fonteSW/cicloSW é carregada por esse método. As posições serializadas antigas devem coincidir, sem mover o ator para obtê-las.

O freeze histórico235 é preservado. Somente o pinMain966 é rebaseado explicitamente para o Main normald942 já publicado por Seed8; os demais234 continuam literais. Fontes novas são privadas. Os diffs e as operações inversas reconstroem os bytes dos predecessores, incluindo EOL. Nenhum README/backlog/produção é alterado.

Limites: a fonte não executa Godot. Este piloto ainda não prova nem publica o contrato, não mede novas paredes/cantos dinamicamente, não resolve os outros seis centros/vãos, norte oculto, acessos cardinais restantes, corridas diagonais, domínio contínuo, quatro materiais ou E1. LOS e cantos são preservados pelo código nativo literal; não se alega uma nova campanha desses casos.
