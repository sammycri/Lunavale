# Protocolo proposto de promoção dos metadados

22/10/2026. Protocolo de promoção dos metadados, sem execução nesta nota. **Montagem do sibling aprovado, equivalência, preflight e troca do pointer antecedem Full05**, pois essa regressão deve testar o pointer novo. **Durante a execução inteira de Full05, zero alterações de assets**, inclusive criação/edição de perfis; iniciar a série somente após fixar e conferir seus novos hashes.

## Identidades e impacto observado no código

A base pendente é `mining_ew_contact01/integration01/profile_pending01.json`, SHA `7eecb56ff9c8f144efa5d3dcb03e05b0a3a23ba80b19035dd2e9a9c75b3cfb60`, identidade experimental `BL01105_mining_tile_contact02_south_and_diagonals`. O pointer04 atual usa `BL01105_mining_family01`, perfil aprovado SHA `ee822a15d54cf01e30424a75c871c98a262233eed058a566d5e9289af9732b55`; o próprio pointer tem SHA `219da436d7f2e9fad73c839574fb6955ed6d95c93a25f53c8a4819db9ff97ac4`.

| Consumidor | Consequência da identidade canônica |
| --- | --- |
| `scripts/mining_family_catalog.gd:13` | Exige igualdade exata entre `pointer.family_id` e o JSON, hash e aprovação de toda a família; não exige um nome canônico específico. |
| `tests/test_mining_family_publication.gd:49` | O preflight opcional constrói pointer **em memória** com `BL01105_mining_family01`. Um sibling com essa identidade passa pelo teste existente; não afrouxar o teste para aceitar o experimental. |
| `scripts/review/mining_family.gd:49` | Guarda `family_id` como identidade da família/captura. Clock depende da direção; rig depende de clip/equipamento. `capture` copia dados e fontes, não busca outra família por nome. |
| `scripts/game_state.gd:899` / `scripts/work_intent.gd:36` | O save atual não contém essa identidade visual. O campo `family` da intenção é o nome da ferramenta, `pickaxe`; preservá-lo. Não há indicação de migração de save por essa promoção, nem prova de migração/gerador V2 aqui. |

Manter `dataset_id` dos clips e equipamentos literalmente iguais. Mesmo com identidade canônica compartilhada com04, **path+SHA do perfil e hashes das fontes** distinguem as versões. Logs/capturas7eec conservam o ID experimental original; não renomear evidência histórica nem agregá-la somente por `family_id`/`dataset_id`/`case.id`.

## Montagem e comparação antes de qualquer troca de pointer

1. Após QA completo da família em uso normal, criar um **novo** sibling aprovado a partir dos bytes7eec preservados. Alterações permitidas: `family_id` canônico; `review_status=approved` no topo, nos oito clips e em cada view dos quatro tiers; um bloco novo e explícito `provenance.publication_metadata01`. Esse bloco vincula path/SHA/ID experimental7eec, pareceres finais e motivo da promoção. As revisões já existentes dos clips permanecem literais. Flags falsas da proveniência de autoria anterior descrevem aquele estágio histórico; não reescrever esses recibos como se já fossem aprovação de ciclo.
2. Produzir diff com **lista exata de JSON paths**. Normalizar apenas os caminhos de identidade/status acima e remover apenas o novo bloco de promoção; o restante dos JSONs deve ser idêntico. Não apagar recursivamente todo `provenance`, qualquer chave chamada `id`, ou o conjunto inteiro de metadados: isso esconderia mudanças. Exigir igualdade absoluta de48fontes/índices SHA/RGBA, pixels, cinco corpos distintos, 0/1/4, seis outras vistas, layers/crops, sockets, ferramentas/tiers, datasets, pivôs, pés, registros, profundidades e agenda475/140|190.
3. Conferir outputs pending/aprovado pelo mesmo resolver, nos32combos e cinco chaves, limites/ticks já usados e posições fracionárias relevantes. Para `resolve`, as únicas diferenças esperadas são o `family_id` superior e `sample.review_status`; equipamento decodificado e `prepared.commands`/arestas/erros devem ser iguais. `snapshot()` inclui o clip e a identidade: usar paths de normalização específicos também nele. Essa comparação propaga a prova visual existente sem alegar uma recaptura; não substitui a validação real do sibling aprovado.
4. Executar **sem mudar o teste** `tests/test_mining_family_publication.gd --candidate-profile=res://.../<novo_aprovado>.json`. A execução mantém o pointer04 real, valida o futuro pointer em memória, exige `Family.publication_gate` completo e exercita32capturas. O experimental7eec não deve ser aceito por esse preflight canônico; sua identidade/status pendentes não são motivo para reduzir o gate.

## Publicação e recuperação

Só o root, após esses recibos e QA, substitui atomicamente o JSON do pointer: enabled=true, identidade canônica, novo path e seu SHA exato. Guardar o pointer04 íntegro para recuperação. Não promover por essa operação os perfis de minerais registrados, seus desenhos/grade, BL-012.03 ou o geradorV2.

O Main carrega o catálogo em `_ready` (`scripts/main.gd:135`); mudar o arquivo não recarrega automaticamente uma sessão aberta. Validar uma **nova instância normal**, sem override de revisão, e os gates finais com novo freeze antes/depois. Uma ação em andamento mantém sua captura anterior; não redirecioná-la para o novo perfil. Em falha, restaurar o pointer04 completo e criar outra sessão de validação, preservando os relatórios de falha. O loader habilitado inválido recusa a família em vez de recuperar silenciosamente outro gesto.

Alternativa tecnicamente possível: aprovar mantendo o ID experimental e usar `Catalog.read_pointer` com esse ID em outro preflight explícito. Isso exigiria evidência/teste adicional e o preflight opcional atual continuaria recusando o ID; não traz benefício funcional ou de save neste incremento. A promoção para o ID canônico com lineage e igualdade estrita é o caminho mínimo proposto, sem modificar testes/catalog/runtime.
