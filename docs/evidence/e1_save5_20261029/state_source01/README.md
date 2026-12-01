# Facade pura de exploraÃ§Ã£o e registro versionados

29/10/2026. ImplementaÃ§Ã£o isolada para a integraÃ§Ã£o Save5 em worktree coordenada pelo agente principal. Este lote sÃ³ acrescenta `scripts/generation/dungeon_exploration_state.gd` e `tests/test_dungeon_exploration_state.gd`; nÃ£o modifica Game, World, Main, leitor V1, codec, geradores, saves, catÃ¡logo ou distribuiÃ§Ã£o normal.

## Contrato schema 2

```text
{
  schema_version: 2,
  explorations: { exploration_key: descriptor },
  instances: { namespace: record }
}
```

Chave de exploraÃ§Ã£o: `s<seed-efetiva>:d<dia>:story|endless`. NÃ£o contÃ©m piso nem versÃ£o, de modo que nÃ£o permite duas polÃ­ticas paralelas para a mesma exploraÃ§Ã£o. O descritor fixa a versÃ£o antes de existir o primeiro piso.

V1: `{generator_version:1,effective_seed:<decimal>,day:<inteiro>,endless:<bool>}`. V2 acrescenta `placement_policy_id`, `terrain_source_sha256`, `capability_keys` e `requested_sizes`. Os tamanhos sÃ£o pares JSON, nÃ£o Vector2i serializado como texto; `floor` nÃ£o existe no descritor. O contexto por piso inclui sua especificaÃ§Ã£o inteira, dia, namespace e digest nativo.

`instances` usa o namespace literal `g1:...`/`g2:...`. O record V1 continua com os sete campos originais `seed,day,floor,endless,layout_digest,resource_hp,removed`. O record V2 Ã© o envelope do codec regenerativo, sem duplicar HP/removidos em outra estrutura. Seu hash Ã© recalculado quando deltas mudam. Um envelope estrangeiro coerente e com a mesma identidade textual nÃ£o passa se sua especificaÃ§Ã£o divergir do descritor, inclusive por capacidade extra nÃ£o solicitada.

Limites: 512 instÃ¢ncias e 1026 descritores. O segundo limite acomoda todos os records V4 possÃ­veis, mais os defaults story/endless atuais, sem tornar uma migraÃ§Ã£o vÃ¡lida impossÃ­vel por insuficiÃªncia de dois descritores. `world_seed` permanece no domÃ­nio Â±(2^53âˆ’1), dias em 1..10.000.000. Seeds efetivas sÃ£o calculadas em inteiro e guardadas como decimal canÃ´nico.

## API

```gdscript
var value: Dictionary = State.empty(world_seed, day)
# Retorna schema 2 com os dois modos atuais fixados em V1, sem pisos.

var upgraded: Dictionary = State.upgrade_v1(old_schema1, world_seed, day)
if upgraded.valid:
    value = upgraded.state

# Somente antes de registrar piso de uma exploraÃ§Ã£o V1 default.
var selected: Dictionary = State.select_new(value, world_seed, day, false, 2,
    ["copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])

var prepared: Dictionary = State.resolve_floor(selected.state, world_seed, day, 1, false)
var registration: Dictionary = State.register_floor(selected.state,
    world_seed, day, 1, false, prepared.data)
var committed: Dictionary = State.replace_deltas(registration.state,
    world_seed, day, 1, false, prepared.context,
    {"ore:1:1:false:1": 1}, {})
```

`valid(value, seed, current_day)` valida estritamente todo o estado. `exploration_key(seed,day,endless)` e `floor_identity(value,seed,day,index,endless)` sÃ£o queries pÃºblicas; a query de identidade nÃ£o regenera todos os pisos, porÃ©m exige descritores estruturais vÃ¡lidos. A simulaÃ§Ã£o deve cachear roster/contexto do piso ao registrÃ¡-lo e invalidar o cache quando o contexto mudar, sem chamar geraÃ§Ã£o em todo frame/getter de HP. O campo de retorno `namespace` dos resultados permanece igual.

`resolve_floor` e `register_floor` retornam `valid, reason_code, namespace, data, spec, record, envelope, context, ids, resource_kinds`. `register_floor` tambÃ©m retorna o estado novo. `data` e `spec` sÃ£o nativos; `envelope` Ã© JSON canÃ´nico (ephemeral em V1); `context` Ã© `{spec,day,identity,native_layout_digest}`. `ids` contÃ©m HP inicial de minÃ©rio/baÃº/inimigo; `resource_kinds` contÃ©m materiais dos recursos/baÃºs. Nenhum mapa substitui a autoridade de deltas do record. `floor` Ã© somente leitura e pode preparar um piso ainda nÃ£o registrado; `replace_deltas` exige registro jÃ¡ existente.

Todas as transaÃ§Ãµes retornam cÃ³pias profundas e validam antes de retornar estado novo. Erros devolvem `valid:false`, cÃ³digo e estado vazio; nunca retornar metade de uma migraÃ§Ã£o. `select_new` aceita repetir a mesma seleÃ§Ã£o canÃ´nica como no-op, inclusive com listas de entrada permutadas. Recusa mudanÃ§as de descritor V2, downgrade ou promoÃ§Ã£o de V1 jÃ¡ registrado. A escolha de capacidades nÃ£o Ã© deduzida do catÃ¡logo atual. Uma configuraÃ§Ã£o pode nÃ£o atender um piso futuro; nesse caso a geraÃ§Ã£o recusa esse piso explicitamente, sem reduzir footprint ou trocar versÃ£o.

`upgrade_v1` sÃ³ aceita estado schema1 V1 compatÃ­vel. Copia records de sete campos literalmente, fixa descritores por records histÃ³ricos e os dois modos do dia atual em V1, mesmo quando ainda nÃ£o visitados. VersÃ£o antiga desconhecida/digest incompatÃ­vel Ã© recusada; o ramo de recuperaÃ§Ã£o antigo permanece responsabilidade separada do loader, sem transformar recuperaÃ§Ã£o com perda em migraÃ§Ã£o aprovada.

## Teste e limites

O teste usa os 18 digests/layouts do corpus V1 preservado de 22/10 como orÃ¡culos puros int64, sem gerar novas expectativas. **Quatorze** casos pertencem ao domÃ­nio de seed de Game e passam por upgrade de record; os outros **quatro** exercitam a recusa correta do mundo fora de Â±(2^53âˆ’1), mantendo seus orÃ¡culos puros vÃ¡lidos. Nos casos migrÃ¡veis, confere futura geraÃ§Ã£o V1 de andar nÃ£o visitado, records literais, roster/namespace/deltas e roundtrip pelo domÃ­nio JSON. O caso V2 cobre seleÃ§Ã£o explÃ­cita, registro de dados canÃ´nicos, HP parcial/remoÃ§Ã£o via codec, identidade estrangeira coerente com capacidades diferentes, mudanÃ§as de descritor e invalidaÃ§Ãµes de HP/contexto. Inclui formatos malformados, limites, versÃµes futuras e record histÃ³rico de dia anterior.

CorreÃ§Ã£o de harness antes da execuÃ§Ã£o: QA identificou que o primeiro teste tratava os quatro seeds fora do domÃ­nio Game como fixtures migrÃ¡veis. A [fonte inicial preservada](test_before_seed_domain02.gd.txt) e o handoff01 documentam essa tentativa. O sucessor02 separa os 18 orÃ¡culos puros, 14 upgrades e quatro recusas; nenhuma regra, limite ou byte da facade foi alterado para aceitar esses seeds.

CorreÃ§Ã£o de parsing posterior: a execuÃ§Ã£o real `--check-only` em Godot 4.7.2 recusou o nome de funÃ§Ã£o `namespace`, palavra reservada nesse motor. O [mÃ³dulo anterior preservado](state_before_reserved_name03.gd.txt) e o [teste anterior](test_before_reserved_name03.gd.txt) mantÃªm os bytes da tentativa. A API foi renomeada para `floor_identity`, sem mudar formatos, validaÃ§Ã£o ou campos `namespace` nos resultados. O handoff03 pina o sucessor; o parse continua responsabilidade da execuÃ§Ã£o da coordenaÃ§Ã£o.

A segunda execuÃ§Ã£o de parse encontrou uma indentaÃ§Ã£o ausente no ramo Dictionary de `_same_json`: o `return false` estava no nÃ­vel do `if`, em vez de dentro dele. A [fonte 04b anterior preservada](state_before_indent04.gd.txt) nÃ£o compilava e nÃ£o sustenta nenhum aceite de execuÃ§Ã£o. O sucessor04 acrescenta somente o tab desse corpo; os outros bytes e o teste permanecem iguais. Nova execuÃ§Ã£o nativa continua necessÃ¡ria.

NÃ£o hÃ¡ I/O de save, consumidores Game/World/Main, gesto/input, recompensa, arte, distribuiÃ§Ã£o ou exportaÃ§Ã£o neste lote puro. NÃ£o hÃ¡ benchmark de 512 pisos. A coordenaÃ§Ã£o executarÃ¡ Godot no worktree e QA independente revisarÃ¡ fonte/resultado antes da integraÃ§Ã£o normal. A mineraÃ§Ã£o 8Ã—4 aprovada permanece intocada.

Correção de parsing seguinte: o motor resolveu as chamadas internas `floor(...)` como a função matemática global, apesar da declaração homônima. O módulo fd06 e seu teste foram preservados como tentativa sem aceite de execução. A API pública agora é `resolve_floor(...)`, incluindo as duas chamadas internas e os testes; a anotação de shadow foi removida. Campos de dados `floor` e o helper privado `_floor` mantêm seus nomes. O handoff05 pina o sucessor para nova execução nativa.

A primeira execução completa `facade01` compilou a fonte fa2f e concluiu 313 verificações/19 casos com uma falha de harness: o caso `home_endless_million` escolhia `1000001` como andar ainda não visitado, fora do domínio 1..1000000 do dispatcher/facade. O gerador puro aceita outro domínio e não poderia autorizar esse contexto persistido. O [relatório original](facade01_failed_report06.json) e o [teste anterior](test_before_floor_bound06.gd.txt) permanecem preservados. O sucessor06 escolhe o andar não visitado 999999 para esse caso, acrescenta uma recusa explícita de 1000001 no modo endless e identifica caso/índice nas mensagens. O módulo fa2f e todos os seus limites permanecem intactos; o sucessor precisa de nova execução nativa antes de aceite.

## Correção de validação por tipo — sucessor07

A suíte real de Save5 encontrou um defeito na facade fa2f: um record V1 com `seed` inteiro provocava `Invalid operands int/String` antes de retornar uma recusa. A exceção resultava em erro em cascata ao consultar `checked.valid`. Apesar de o harness imprimir 180 checks sem falhas booleanas, o [console preservado](save5_01_false_pass_console07.txt) contém SCRIPT ERROR e **a execução não passou**. Contagem/assertivas não anulam erro do motor.

O [módulo anterior](state_before_variant_guards07.gd.txt) e o [teste anterior](test_before_variant_guards07.gd.txt) ficam preservados. O sucessor07 exige `String` antes de comparar `record.seed`, `descriptor.effective_seed` e políticas; exige SHA256 textual de 64 dígitos hexadecimais antes de comparar digests/SHA. O limite de schema continua igual. A boundary do record V2 também confere tipos antes de chamar o codec congelado, para retornar um erro estruturado em vez de uma exceção de Variant.

O codec público tem caminhos semelhantes consumidos por ProofSession e FloorView; a coordenação fará a correção desse módulo separadamente no worktree e QA registrará seus novos hashes. As guards desta facade não são apresentadas como solução para todos os consumidores do codec antigo.

O teste acrescenta 40 controles de tipo inválido (inteiro, bool, Array e Dictionary) nos campos V1/V2 relevantes, verificando recusa estruturada e imutabilidade. Cada execução precisa também de console nativo sem SCRIPT ERROR; um JSON com `passed:true` isolado é insuficiente. Novo parse e execução da coordenação permanecem necessários antes de aceite.

## Binding privado de deltas — sucessor08

O [benchmark real anterior](benchmark_before_fast08.json), executado pela coordenação com oito efeitos `Game.resource_action_result` e cache aquecido, identificou hitch de geração repetida. Medianas para 1/6/12 pisos registrados: V1 10,8/32,2/58,0 ms e V2 51,5/142,4/286,1 ms. Esse resultado justifica o incremento; números prévios não são apresentados como desempenho do reparo.

O módulo acrescenta `prepare_delta_binding(prepared)` e `apply_verified_floor_deltas(binding,hp,removed)`. Os caminhos públicos estritos `valid`, `resolve_floor` e `replace_deltas` continuam intactos. A preparação faz **um encode canônico por criação de binding**, regenera/valida layout e deltas, reconstrói o roster a partir do layout codificado e confronta o contexto/record/IDs completos. O record V2 passa a ter números JSON canônicos antes do rehash. O resultado é uma cópia profunda `{binding_schema,context,ids,record}`.

O apply não gera pisos nem chama encode/decode. Confere limites de 2000 IDs/deltas, namespace completo dos IDs conhecidos, famílias, HP inicial e parcial integral, removidos estritamente `true` e ausência de conflitos. Copia somente o record do piso, substitui os mapas e recalcula o hash do envelope V2 com o prefixo e a serialização canônica do codec. V1 preserva seus sete campos e metadados literais.

**Fronteira de confiança obrigatória:** um binding é um cache privado e efêmero do consumidor, não um formato de save ou comprovante fornecido por caller externo. `apply_verified_floor_deltas` não autentica a origem de qualquer Dictionary arbitrário. Antes de usá-lo, Game deve conferir que o estado atual permanece igual ao último snapshot totalmente validado; uma divergência exige validação integral e reconstrução/invalidação do cache. O cache precisa vincular contexto completo, e seus dicionários não podem escapar por alias. Pack/save/load continuam com validação integral. A coordenação é responsável por implementar e testar esse atestado no consumidor; o teste puro não o substitui.

O teste acrescenta dois casos de binding V1/V2: preparação após JSON parse, comparação com a transação regenerativa estrita, decode independente do novo envelope V2, normalização e controles de IDs alheios/HP/tipos/conflitos/limites/aliases. Os dados preparados adulterados de roster ou contexto são recusados pela factory. Controles simples do binding são defensivos; não transformam a API rápida em autorização para um binding arbitrário. O consumidor precisa de testes próprios para mutação maliciosa do estado público e invalidação do cache.

O [módulo anterior](state_before_fast_binding08.gd.txt) e o [teste anterior](test_before_fast_binding08.gd.txt) permanecem preservados. O handoff08 identifica os sucessores para execução nativa e novo benchmark. Nenhum ganho em ms é afirmado antes dessa execução; o agente não executou Godot nem alterou Game/World/Main.

### Associação ao contexto registrado — sucessor09

O consumidor também dispõe de `binding_matches_context(binding:Variant,expected_context:Dictionary)->bool`. Esse helper valida campos/tipos básicos do binding/contexto/record antes de compará-los e usa igualdade estrutural com números JSON normalizados para confrontar o contexto **inteiro** com o contexto registrado mantido independentemente pelo consumidor. Um binding canônico de outra configuração, com a mesma identidade textual mas capacidade extra/digest diferente, é recusado para aquele contexto esperado.

O helper não estabelece proveniência se tanto binding quanto contexto esperado vierem do mesmo input não confiável. Game precisa manter o contexto registrado e o binding em cache privado, validar/atestar o estado público e invalidar o cache quando houver divergência. Não persistir o binding em arquivo nem aceitá-lo como substituto do codec/validador de save. A comparação também não regenera ou autentica o layout do record, pois a factory já o verificou e o consumidor conserva sua propriedade exclusiva.

O teste inclui associação após JSON parse, tipos inválidos, dia/digest divergentes e um segundo binding **legítimo**, criado pela factory com capacidades estrangeiras, contra o contexto original. O estado pré-helper08 fica preservado em `state_before_context_checker09.gd.txt` e `test_before_context_checker09.gd.txt`; o handoff09 é o corte final entregue para execução da coordenação.
