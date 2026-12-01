# Reader de direção única e builder S

`tests/mining_direction_review_source.gd` é novo e não substitui o leitor N pinado `tests/north_human_review_source.gd` (SHAf811…). `read(path,expected_sha)` valida bytes de uma fixture JSON dentro do projeto; `validate_fixture(raw)` atende uma fixture já lida. Nenhum dos métodos cria aprovação artística, certifica palmas ou modifica catálogo.

Retorno válido compatível com a bancada: `fixture`, `clip`, `samples`5, `equipment` plano porview_id, `equipment_by_key`5, `textures` porpath, `idle_path`, `source_hashes`, `direction`, `view_name`, `tier:starter`, `keys:5`. Acrescenta `key_starts` em **segundos**, `duration_seconds:0.475` e `contact_seconds`. N/norte/diagonais superiores/laterais usam0/.100/.140/.180/.400, contato.140; S/diagonais inferiores usam0/.150/.190/.230/.400, contato.190. Reconhecer outras direções não cria suas artes: cada fixture continua contendo exatamente uma direção e starter, sem família8×4.

Schema da fixture é o mesmo da N8cd: `schema_version:1`, `dataset_id`, `actor:hero`, `family:pickaxe`, `direction`, `tier:starter`, `tier_index:0`, `duration_seconds`, `contact_seconds`, `clip`, `equipment` plano, `source_hashes`, `idle_path`. `clip` mantém64×64/pivô32,60/registro0,0/altura56 e cinco frames com layers/sockets/tool/palm_provenance. Equipment possui fontes/retângulos e anchors próprios e os segmentos reais. Fechamento de fontes é exato e dinâmico; não impõe contagem artificial de PNGs. Leitura usa bytesPNG nativos, `Semantic.decode_sample/decode_equipment` e `Renderer.prepare` a47px. Igualdade numérica de pares usa componentes, evitando o problema JSONdouble/Arrayint anterior. O contato nativo canônico é validado pelo renderer, sem mover ator ou alvo.

Proveniência de mãos aceita os dois formatos reais: booleans observados explícitos da N ou testemunhos por palma herdados da S. Exige o dicionário não vazio e preserva dados literalmente. Não converte guias ocultas em palmas observadas nem ativa secundária inativa. Validade geométrica não implica duas mãos certificadas ou contato óptico observado.

`assets/art/action_v6/mining_south_projection01/build_fixture01.py` foi preparado **sem executar**. Parse AST Python passou; não houve parse/execução Godot por este agente. Executar somente após root confirmar PNG/receipt prontos. O script exige:

- Base literal59858, sem alteração de bytes.
- `tool01/source01.png` nativo200×56RGBA8, cinco vistas40×56. O helper lê apenas o header e bytes para metadados/hashes, sem editar PNG; a decodificação real continua sendo feita pelo reader.
- `tool01/receipt01.json`: `png_sha256`, `frames` com cinco rects `[0/40/80/120/160,0,40,56]`, `grip_primary:[14,32]`, `grip_secondary:[14,24]`, `working_edges:[[21,16],[24,13],[24,9],[24,9],[22,14]]`.

Produz exclusivamente `fixture_pending01.json` e `fixture_pending01_build_receipt.json` novos, recusando destinos existentes. Preserva corpos/layers/sockets/palm_provenance/start_phase/contact_native/origin/rotation/visible/depth/segments daS59858; reatribui dataset/views e fonte/rect/edges autorados pelo root. A S resultante referencia seis PNGs corporais únicos +toolatlas+idleS =oito fontes. IDs novos são `south_load/advance/contact/settle/recover`, dataset `BL01105_S_Lunavale_starter01`. Todos os indicadores de aprovação/publicação permanecem falsos. Registra o builder, baseline, fonte/receipt e hashes reais.

Reader inicialSHA`96b4dd824f4d26c2f447b39573a93f0d2956d2ff598b75698e03e81ab6c380cc`; helperSHA`c484cde58bdacd4e00d3475d37e16175d4279802e0e57eeae3feb2167ea77622`. Root deve conferir diagnóstico/parse do reader antes da bancada S. O helper não foi importado/executado e nenhuma fixture ou arte foi gerada por este agente nesta entrega.
