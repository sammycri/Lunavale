# Piloto puro da distribuição V2 — decisões01

22/10/2026. **Não consumido pelo jogo.** Foram criados somente `scripts/generation/dungeon_generator_v2.gd`, `tests/test_dungeon_v2_generation.gd` e esta nota. Nenhum dispatcher, gerador ativo/V1, World, Game, Persistence, catálogo, save ou projeto foi alterado. Não houve execução de Godot por este agente. A retenção artística da pedra2×2 e os gates de mineração permanecem independentes deste piloto lógico.

| Fonte nova congelada | SHA256 |
|---|---|
| `scripts/generation/dungeon_generator_v2.gd` | `8c02bfa77ce3f35f8c55a4bcb3fcc9c45c80b13394d5bd087c09ed1b6a184d60` |
| `tests/test_dungeon_v2_generation.gd` | `8e1e9fd5e43ba6d56fda0e50a451bbc8ff846c12982e4cdc4ade6c809f3b09b4` |

## Contrato deliberadamente separado de Save4

`generate(input_seed, floor_index, endless, capability_keys, requested_sizes)` exige os dois conjuntos explícitos. O seed é o valor entregue ao gerador, sem acrescentar dia implicitamente. Tamanhos são `Vector2i` estritos em1×1/2×1/1×2/2×2; capacidades são chaves literais `kind/WxH` dos quatro materiais conhecidos. Duplicadas, desconhecidas, ausentes e coerções de arrays/Vector2 são recusadas. Não existe escolha de PNG nem aprovação artística nesse módulo.

A ordem canônica de tamanhos é1×1,2×1,1×2,2×2; capacidades seguem a ordem literal stone/copper/iron/crystal com esses quatro tamanhos em cada material. Permutar a ordem dos mesmos conjuntos não muda dados, posições ou digest. Capacidades conhecidas extras são aceitas e registradas: não alteram a distribuição se não forem usadas, **mas mudam o digest**, pois fazem parte da identidade explícita. Futuros saves/dispatcher precisarão fixar política e conjuntos; não podem inferi-los do catálogo mutável do dia.

Sucesso retorna `{valid, reason_code, data, digest, placement_attempts, candidate_count}`. Erro retorna `data={}` e `digest=""`, com motivo e detalhes pequenos; não fornece um piso parcial ou substitui2×2 por1×1. A assinatura não tem um tamanho padrão silencioso. Pedido explicitamente1×1 continua permitido, sem alegar variantes grandes existentes.

O `data` possui `generator_version=2`, `placement_policy_id=lv_tiles_v2_access_park_miller_01`, `navigation_model=cardinal_all_entities_static_cell_blockers`, versão/hash do terreno V1, seeds separados, modo/profundidade, capacidades e tamanhos canônicos, terreno/spawn/escada, rota/células protegidas e entidades. Cada entidade contém `kind`, `hp`, `tile_origin`, `tile_size`, `pos`, `access_cell`, `access_path`; centro exato `(2*origin+size)*16`. Não recebe `id` persistente ou `cell`1×1 ambíguo. Listas de baús também passam a registros próprios V2. **Essa saída não deve ser enviada ao Save4 ou World atuais.**

## Distribuição, limites e acesso

Terreno, spawn, escada, quantidades, ordem de conteúdo, materiais, HP, inimigos, dois baús e guardião vêm do V1 congelado SHA `b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d`. Não há pedras adicionais inventadas. A nova versão altera a implantação fora da saída/digest V1, sem reinterpretar IDs antigos. A validação regenera o mesmo terreno V1 para confrontar origem e quotas; isso não é um retry com outra semente para escapar de um erro de espaço.

Cada tamanho solicitado recebe ao menos um minério. Os restantes seguem um ciclo fixo que favorece1×1 quando ele foi solicitado; a ordem de trabalho coloca áreas maiores antes das menores e usa prioridades/ordinais literais nos empates. Depois a saída restaura a ordem dos registros de conteúdo. Nenhuma quota obrigatória é descartada se faltar espaço.

Uma instância local Park–Miller31 (`state*48271 mod2147483647`) embaralha uma lista finita das origens de chão, a partir de seed/modo/profundidade normalizados com aritmética limitada. Não depende de `randf` global nem do estado de RNG do jogador; os produtos cabem em int64. O **terreno** continua dependente da implementação V1/Godot, protegida pela referência V1 existente; isso não congela o motor para todas as plataformas.

A rota cardinal spawn→escada fica protegida. Para aceitar uma entidade, todas as células de seu footprint precisam ser chão e livres de outras entidades/rota. Um flood com o candidato inteiro bloqueado escolhe uma célula exterior cardinal alcançável e protege seu caminho até o spawn contra colocações posteriores. A validação final trata **minérios, baús e inimigos como bloqueadores estáticos conservadores**. Assim nenhuma reserva mineral sobrepõe entidade obrigatória ou caminho de acesso; não se promete acesso contínuo durante deslocamentos/combate dos atores dinâmicos no runtime.

Há uma passagem finita pela lista de candidatos por entidade, sem encolhimento ou tentativa infinita. O limite de verificações é `candidate_count * entity_count`. Uma implantação gulosa pode recusar um pedido que outro empacotamento conseguiria acomodar; o piloto informa esse resultado honestamente, sem afirmar impossibilidade geométrica absoluta ou publicar a distribuição.

## Prova preparada e limites

O teste possui24casos diversos: seeds negativas, além de2^53, perto de int64, clamps de história, profundidades materiais/guardiões e infinito até1.000.000. Repete os pedidos e permuta ambos os conjuntos. O oráculo independente enumera cada célula ocupada e usa outro flood NESW/visited para verificar sobreposição, paredes, escada/spawn, centro, material/HP/quota V1, quatro tamanhos, acesso exterior e rotas, sem depender apenas de `V2.validate_floor`.

Mutações de2×1/1×2/2×2 incluem sobreposição pela célula distante, cruzamento parcial da rota, parede, centro deslocado, tamanho inválido, acesso interior, remoção de capacidade/guardião/baú, HP e versões incorretos, IDs antigos, tipos de terreno e overflow de Rect2i. Há pedido denso explícito `82424/andar1.000.000/infinito/somente2×2` para demonstrar recusa determinística sem piso parcial. A exploração matemática Python sobre os18terrenos V1 **já preservados** indicou recusa nesse terreno após27tarefas; essa leitura não executou o GDScript nem certifica seu corpus24. A execução nativa pertence à coordenação.

Comando focal preparado, para pasta de resultado nova:

```powershell
& $Godot --headless --path . --script res://tests/test_dungeon_v2_generation.gd -- --evidence-root=res://test-results/dungeon-v2-pure01
```

Resultado nativo ainda pendente nesta entrega. A saída registra agregados pequenos/digests e hashes antes/depois. Nenhuma imagem é produzida. Não comprova migração de save, dispatcher, reconstrução no World, física/combate de atores dinâmicos, descoberta, arte/variantes aprovadas, todos os seeds/motores/dispositivos ou publicação. Essas dependências continuam no backlog e no `resource_generation_plan02.md`.
