# Vinculação inicial da variante ao Stroke opt-in

**Coerente e favorável.** Escolher explicitamente a aparência do tier durante a captura transacional é diferente de substituir a vista depois do início. O teste legado em `test_mining_pose.gd` aceita outra paleta com a mesma geometria; a restrição nova deve existir só na captura opt-in, sem invalidar esse comportamento.

A geometria do perfil continua a referência: keys, tip, origem, heading, duração, active_from/to, canvas e três anchors não mudam. A factory seleciona a vista canônica **do tier capturado**, valida a geometria/densidade e o dataset/revisão visual, então duplica o Stroke e vincula somente `tool.path` à PNG real dessa vista. O path representativo do perfil fica num campo separado de proveniência, por exemplo `profile_tool_path`; não alterar o profile/global nem tratá-lo como uma variante que foi trocada silenciosamente depois.

O piloto pode exigir `rect=(0,0,canvas)` e PNG completa, sem atlas. A dimensão da fonte carregada/cadastrada deve corresponder a esse canvas; só o retângulo caber dentro de uma textura maior não prova que é a PNG completa. Outra dimensão, anchor, escala, dataset ou tier ausente recusa antes do commit. Nunca usar starter porque cobre/ferro está faltando. A igualdade de metadados não aceita automaticamente a arte da variante: a PNG continua exigindo revisão da orientação, mãos e aresta opaca reais.

**Uma cópia vinculada alimenta os três lugares:** `pending_tool_action.stroke`, `active_mining_stroke` e o contexto visual congelado. Vincular apenas o helper deixaria duas identidades diferentes dentro da mesma ação, embora a matemática de contato ainda coincidisse. Depois do commit não há outro remapeamento por tier, alias ou reload. O path/rect/dataset/tier capturados passam a ser a identidade exata; `profile_tool_path` é apenas proveniência. O próximo golpe pode capturar outra variante. Nenhum key/alcance precisa mudar, e a revisão geométrica do profile pode permanecer a mesma, registrando separadamente essa vinculação de aparência.

## Quatro provas adicionais ao contrato anterior

1. Perfil representativo starter + vista cobre compatível: iniciar aceita e todos os snapshots/cópias usam o path cobre. Profile original permanece byte/value igual; `Stroke.sample` dá a mesma ponta/origem/ângulo em todas as fases comparadas, antes/depois da vinculação.
2. Cobre ausente ou canvas/anchor/escala/dataset/rect incompatíveis: recusa atômica, sem timer/sequence/pending novos nem fallback starter. Incluir PNG maior com um recorte do tamanho esperado, para conferir a regra de fonte completa deste piloto.
3. Depois do início, trocar Game.equipment, recarregar/alterar vistas ou tentar retornar ao starter não troca o que desenha nem a identidade do Stroke. A próxima ação captura ferro; a anterior conserva cobre durante ida/hold/retirada.
4. O unit legado de variante/paleta continua passando sem a flag. A nova guarda não deve ser inserida globalmente em MiningPose para proibir os paths que o legado já permite.

Nenhum script, API, arte ou profile foi alterado nesta revisão.
