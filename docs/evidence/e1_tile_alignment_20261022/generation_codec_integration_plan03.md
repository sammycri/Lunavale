# Próximo incremento de BL-012.03: versão, layout JSON e deltas

22/10/2026. Plano por leitura dos consumidores reais, sem alterar código, assets, saves ou executar Godot. Complementa `resource_generation_plan02.md`; não cria outro backlog. O objetivo seguinte é um piso de prova com uma entidade 2×2, dano parcial, reload e remoção, mantendo V4 existente em V1. Publicação de minerais e distribuição normal permanecem fora deste incremento.

## Onde a versão precisa chegar antes dos IDs

| Fonte atual | Alteração necessária no próximo incremento autorizado |
| --- | --- |
| `scripts/dungeon_persistence.gd:7–17,38–76` | `empty`, `identity`, `make_record`, `valid` e `compatible` usam o gerador global. `valid` exige estado de **3 campos** e record de **7 campos**. Acrescentar layout/política no record atual não é compatibilidade silenciosa: precisa de schema explícito. Regenerar e conferir layout/digest **antes** de produzir `legacy_ids`/`resource_kinds` (`:22–32`). |
| `scripts/game_state.gd:769–809` | `current_dungeon_namespace`, registro e reconstrução dos caches precisam da versão/especificação persistida. Hoje registro compara somente `Generator.GENERATOR_VERSION` e chama `Generator.generate`; cache ausente também regenera pelo gerador corrente. A chave deve vincular exploração, versão e layout aceito; não basta o texto `ore:dia:piso:modo:ordinal`. |
| `scripts/game_state.gd:811–895` | HP e removidos são autoridade do record da exploração; conservar essa transação única. Uma área de quatro células continua um ID/HP/recompensa. Nunca transferir deltas por posição parecida, tamanho, material ou ordinal de outra versão. |
| `scripts/world.gd:391–419` | Escolher layout validado pela versão antes de construir a cena. V1 continua `ore.cell`/1×1 e baú `Vector2i`. V2 entrega registros de minério/**baú/inimigo**, com `tile_origin`, `tile_size`, `pos`; não tem `cell`. Centro V2 é `origin*32+size*16`. Adaptar representação ao World, sem acrescentar campos à saída/digest V1. |
| `scripts/main.gd:703–710` | Spawn/saída continuam `Vector2i`, mas inimigo V2 não tem `e.cell`. Adaptar posição pela versão ou representação de instância preparada pelo World, preservando ordinal, HP inicial e caminho de recompensa. Não resolver só o minério e deixar inimigos/baús incompatíveis. |
| `scripts/world.gd:421–443` | Navegação/colisão já enumeram `Grid.footprint`; usar o retângulo V2 completo e deltas do record aceito. Após quebra, liberar as quatro células juntas, sem liberar vizinho/parede. Esta infraestrutura não prova que `build_mine` já consome V2. |
| `scripts/game_state.gd:68–100,482–514,922–954` | Nova história/sono e migração V1–V3 de **save** chamam `DungeonState.empty()`; migração antiga regenera removidos pelo gerador global. A migração antiga deve fixar explicitamente **gerador V1**, incluindo andares não visitados. Nova versão pode ser selecionada numa exploração nova, nunca impondo sono/reset durante load. |

O dispatcher puro deve receber versão e especificação explícitas; não consultar catálogo atual para reconstruir um piso salvo. Para V1, usar o módulo congelado e o digest histórico. Para V2, fixar `placement_policy_id=lv_tiles_v2_access_park_miller_01`, terreno V1/SHA, `navigation_model`, `capability_keys` e `requested_sizes` canônicos. As capacidades conhecidas mas não solicitadas também entram na identidade V2 atual: não removê-las para “otimizar” o save.

## Codec mínimo, sem serializar Vector como texto

`DungeonPersistence.digest` (`:13`) usa o JSON nativo de V1; preservá-lo exatamente. O corpus V1 contém `canonical_layout_json` para comparação, **não** um decoder de layout. V2 (`scripts/generation/dungeon_generator_v2.gd:75–83`) usa outro digest, prefixado por `lunavale:dungeon:v2:`. Não substituir um pelo outro nem calcular o digest V1 sobre uma versão normalizada.

Proposta de módulo puro novo para o ensaio: envelope `lv_dungeon_layout_v2_json01`, `generator_version=2`, payload de layout JSON explícito, `native_layout_digest` do gerador e `payload_sha256` com prefixo próprio do codec. O payload preserva os **22 campos** de V2 e a ordem das listas/ordinais. Não persistir `placement_attempts`/`candidate_count` como se fossem campos do layout; ficam no recibo do gerador.

- `spawn`, `exit`, `requested_sizes`, `protected_route`, `protected_cells`, `tile_origin`, `tile_size`, `access_cell` e cada `access_path`: arrays `[x,y]`; componentes finitos, inteiros exatos e limitados **antes** de criar `Vector2i`. `pos`: array explícito convertido a `Vector2`, com centro verificado. Não usar `str(Vector2i)` nem analisar strings `"(x, y)"`.
- `tiles`, dimensões/índices e HP de minério/baú voltam a `int`; HP de inimigo volta a `float`, como V1/V2 autoram. JSON pode ler `2` como número flutuante; validar integralidade e reconstruir o tipo definido pelo schema, sem cast truncando valores. O validador V2 exige esses tipos.
- Sementes integrais do envelope usam decimal canônico e limite int64 antes da conversão. `input_seed` já é string em V2; preservar a distinção entre semente efetiva de entrada, `terrain_seed` e `placement_seed`. Não mudar os campos numéricos externos V4 nem o seu contrato de `world_seed` (atualmente limitado a ±(2^53−1), Game `:975`) nesta etapa.
- Preservar `kind`, `hp`, área e ordem de **ores/chests/enemies**, todos com sete campos V2. Decodificar o piso inteiro, conferir hash do payload, validar ocupação/BFS e comparar dados/digest com uma regeneração pela **mesma versão/especificação fixada**, antes de associar deltas. `V2.validate_floor` sozinho prova forma/quotas/acessos, não que qualquer layout aceito é a disposição canônica daquele seed.

O codec também valida deltas separados: ID conhecido daquela lista/namespace; HP inteiro `1 <= hp < hp_inicial`; removido somente `true`; ausência de HP para removido; nenhum ID duplicado, de outro piso/modo/dia ou inexistente. Os deltas não entram no hash do layout imutável. Aplicar primeiro todo o conjunto validado; uma falha não deixa piso parcial ou estado vivo parcialmente modificado.

## Preservação concreta de V4

Saves V4 válidos continuam gerador V1 naquele dia, incluindo futuros andares da exploração. Conservar `g1:…`, digest histórico, sete campos do record, HP/removidos e IDs textuais; `removed` plano continua apenas projeção do namespace ativo mais IDs externos. Preservar também campanha, inventário, coleções, `outdoor_resource_hp`, `pending_rewards`, `reward_receipts` e RNG. Nunca ler V4 como V2 por ausência do novo campo.

Persistir layout/especificação/deltas V2 exige schema novo, pois o atual recusa campos extras. Para a futura integração em arquivo normal, a escolha pequena e segura é **Save5 com dungeon_state schema2**, mantendo leitor V4 explícito e migração estrutural sem remapear V1. Não alterar agora as constantes. Na implementação, `Game._validate_save_data:969` hoje aceita `[1,2,3,SAVE_VERSION]`: subir a constante para5 sem acrescentar4 derrubaria justamente os V4. O ramo antigo de dungeon_state precisa continuar disponível, em vez de fazer todas as versões passarem pelo validador schema2.

Uma exploração mantém uma versão/especificação, sem misturar pisos V1/V2 neste incremento. O envelope novo de uma exploração V1 preserva records antigos literalmente; uma exploração V2 guarda a especificação fixada e seus layouts codificados. O load não escreve o original. Só um save posterior autorizado grava o schema novo, preservando `.bak` válido e a sequência de validação do JSON real→`.tmp`→backup→rename (`Game:1104–1140`). `unpack` continua atômico antes de aplicar campos (`:904–916`). Não promover uma exploração V1 ao regravar.

Versão/política/codec desconhecidos não autorizam gerar com a atual nem reaplicar ordinais. Manter arquivo original e recusar o ensaio sem mutação. A recuperação existente (`Game:1155–1183,1195–1204`) faz cópia verificada e limpa deltas da mina; é recuperação com perda da exploração, **não** evidência de migração sem perda. A integração de versões suportadas deve passar sem cair nela.

## Primeira entrega executável após o freeze

Primeiro, somente módulos novos de dispatcher/codec e teste focado, sem consumidor normal: um piso V2 fixo (semente efetiva `82424`, andar1 story), capacidades explícitas `copper/1x1,copper/2x2`, tamanhos solicitados1×1/2×2. O V2 preserva cotas V1: não inserir pedra extra para usar a arte stone2×2 disponível. Esta etapa é lógica; capacidade simbólica não certifica PNG aprovado de copper2×2.

O teste deve passar por **encode→JSON.stringify→JSON.parse→decode**, conferir igualdade nativa completa, digest próprio V2 e determinismo de regeneração; incluir semente decimal negativa/grande, números fracionários/fora de limites, área/ordem alteradas, capacidade/política incompatível e delta de outro namespace. Reutilizar o corpus18 V1 para exigir os mesmos layouts/digests/IDs; não recapturar baseline como resultado esperado. Isto fecha codec/dispatch puros, não o load real.

Em seguida, sob liberação separada de Game/DungeonPersistence/World/Main, um slot temporário isolado e **um piso de prova**: registrar V2 validado, aproximar naturalmente de uma célula de copper2×2, aplicar starter2→1, salvar/reabrir via fluxo normal e atingir outra célula1→0; conferir um ID/HP, vizinho intacto, quatro células liberadas, recompensa uma vez e gesto vazio sem duplicação. Um segundo fixture V4 real com HP parcial e outro ID removido deve carregar, entrar em mina V1, regravar/reabrir e preservar exatamente esses significados/recibos. Relatórios distinguem essa geometria sintética de uma captura artística; não ativar catálogo de minerais ou distribuição normal para obter o teste.

Este recorte não inclui nova distribuição externa, coop, economia, conteúdo E2, migração de todas as combinações de piso ou publicação. Os gates existentes V1/V2 continuam preservados; a entrega seguinte acrescenta o que ainda falta: codec real, despacho coerente e ida/volta de arquivo sem perder o significado dos deltas.

## Fontes lidas

Hashes SHA-256 no momento da leitura; esta nota não faz alterações nelas:

| Fonte | SHA-256 |
| --- | --- |
| `scripts/game_state.gd` | `f3ae4117b12502cb34421ffa9ef5c382bde867a1522af61a801b9f7a79890d88` |
| `scripts/world.gd` | `793ad905e52d87573b0b6d24a842630437729598fa236ef9ba17037f2275381d` |
| `scripts/dungeon_persistence.gd` | `d11b95cf5bec315d32efea964224d55bd2f9e1d34b7b4ae4755e4fc4e73d7633` |
| `scripts/dungeon_generator.gd` | `505e0b88757d8fada44c646f3dcce376c6a6ce1073f9fdef2ce40416efc07b0e` |
| `scripts/generation/dungeon_generator_v1.gd` | `b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d` |
| `scripts/generation/dungeon_generator_v2.gd` | `d16e7e6f1a40bb955a186921e43c971a9d8e6b748d51db907976c3253a90799d` |
