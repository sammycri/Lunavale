# Draft inerte: dispatcher e codec de layouts

22/10/2026. Somente esta pasta documental; `.gdignore` impede importação incidental. Nenhum arquivo de produção/teste existente foi alterado. Root copiará **os mesmos bytes**, após seu freeze, para:

- `dungeon_generator_dispatch.gd` → `scripts/generation/dungeon_generator_dispatch.gd`;
- `dungeon_layout_codec.gd` → `scripts/generation/dungeon_layout_codec.gd`;
- `test_dungeon_layout_codec.gd` → `tests/test_dungeon_layout_codec.gd`.

Os preloads já usam esses destinos finais. Este draft não pode ser executado antes da cópia. Não roda no Full05 e não modifica Save4, Game, World, Persistence, geradores históricos ou catálogos.

## Interface fixada

`Dispatch.generate(version:int, effective_seed:String, floor:int, endless:bool, capabilities:Array=[], sizes:Array=[])` retorna `{valid,reason_code,data,digest,spec}`. Piso/contexto são canônicos: story1–12, endless1–1000000. Semente decimal int64 estrita, sem float/zero à esquerda. V1 só aceita configuração vazia; V2 exige capacidades/tamanhos explícitos e devolve conjuntos canônicos. Versão desconhecida/falha não tem fallback ou piso parcial.

`Codec.encode(spec:Dictionary, day:int, resource_hp:Dictionary={}, removed:Dictionary={})` retorna `{valid,reason_code,envelope}`. `spec` é a saída canônica do dispatcher. `Codec.decode(value:Variant)` retorna `{valid,reason_code,spec,identity,data,digest,resource_hp,removed}`. Em recusa, campos de dados/deltas ficam vazios.

Envelope `lv_dungeon_layout_json_1`: spec explícita, dia, namespace, layout JSON explícito, digest nativo da versão e hash do envelope sem o próprio hash. O hash externo inclui deltas; o digest do layout não. Vetores são pares, sementes são strings; tipos int/float nativos são restaurados por campo. O decode regenera pelo dispatcher e exige layout **inteiro**/digest/especificação iguais antes de associar IDs/deltas; validação estrutural isolada não aprova um piso.

Namespace puro `g<version>:s<effective_seed>:d<day>:<story|endless>:f<floor>`. Os18 casos preservados V1 verificam igualdade literal com o namespace histórico. O codec **não recebe world_seed e não soma day*997**; a futura ponte com Game deve fornecer e conferir esse contexto. Esta igualdade no envelope não implementa load/migração V4. IDs permanecem `ore/chest/enemy:day:floor:mode:ordinal`; HP parcial somente de minério conhecido, remoção true e nunca simultânea com HP.

## Prova planejada e limites

Teste SceneTree puro com JSON.stringify/parse real, corpus18 V1 preservado (digest/identidade/roster/deltas), V2 com capacidades legítimas1×1/2×2 e conjunto completo, extremos int64, alterações de ordem/layout/configuração/digest/deltas e recusas sem piso parcial. Mutações re-hashadas devem continuar recusadas pela regeneração canônica. Sem arquivos pessoais, Main, InputEvents, persistência real, aprovação artística, publicação ou suporte a Save5.

Root executará após copiar/importar, usando pasta inédita: `GodotConsole --headless --path . --script res://tests/test_dungeon_layout_codec.gd -- --evidence-root=res://test-results/<nova_pasta>`. Resultados nativos e hashes de freeze serão registrados separadamente; nenhuma execução é alegada por este draft.
