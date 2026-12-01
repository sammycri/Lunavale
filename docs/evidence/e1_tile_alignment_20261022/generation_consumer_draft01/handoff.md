# Ensaio consumidor V2 — contrato antes da implementação

22/10/2026. **CONGELADO, NÃO EXECUTADO. Instalação e ensaio nativo bloqueados pelo gate NW.** Cópias inertes somente nesta pasta; o root decide qualquer revisão/cópia posterior. `.gdignore` mantém o draft fora de imports incidentais. Produção/Main/projeto/assets/runner/backlog permanecem intactos; preloads apontam aos destinos finais, não às cópias documentais.

## Schema e APIs

- Default: Save4, `dungeon_state` schema1/V1 **inalterado** (3campos, records históricos de7campos). Saves1–3 migram explicitamente paraV1; V4 mantémV1, inclusive pisos não visitados. Nenhum reset/sono/limpeza na carga.
- Opt-in: `Game.configure_dungeon_v2_review(capabilities:Array,sizes:Array)` somente numa exploração nova, vazia e fora da mina. A ativação fixa configuração canônica e seleciona Save5 nesta sessão. `new_game` volta ao default4/V1; load4 não habilita troca da exploração. Nenhuma seleção automática de capacidades de catálogo.
- Schema2: `{schema_version:2,generator_version:2,generation_config:{placement_policy_id,terrain_source_sha256,capability_keys,requested_sizes},instances:{namespace:record}}`. Configuração JSON com pares de tamanho; um único conjunto por exploração. RecordsV2 têm os7campos base +`spec` JSON completa +`layout_envelope` **imutável**, gerado pelo Codec com mapas de progresso vazios. HP/removidos externos são a **única autoridade mutável**, validados contra o roster confirmado. Não há segundo mapa live para sincronizar nem full encode/regeneração por golpe.
- `DungeonState.floor_for_context(state,world_seed,day,floor,endless)` fixa spec completa/namespace/digest/dados pela versão. `record_for_context(record,expected_context)` exige contexto fornecido pela autoridade, antes de decode/IDs. Confrontar seed efetiva, dia, piso/modo, versão, política, terreno, capacidades, tamanhos, digest e dados. Envelope estrangeiro coerente não substitui contexto do Game. `progress_valid` confere deltas externos contra o roster fixado; o cache vincula todos os metadados/layout imutáveis e volta a validar se essa ligação mudar.
- `Game.dungeon_floor(floor,endless)` fornece o layout validado ao World; `register_dungeon_floor` confronta esse mesmo contexto antes de criar IDs/caches/projetar removidos. V2 inválido recusa sem fallback/recuperação que apague exploração. Leitor reconhece1/2/3/4/5; writer permanece4 por padrão e5 após opt-in/load5.
- World adapta minério/baú/inimigo V1/V2 sem editar saída/digest dos geradores. Expõe `dungeon_entity_position(entry)`; **único delta solicitado ao root em Main: posição de spawn do inimigo passa por esse método**, mantendo IDs/HP e restante literal.

## Prova de integração delimitada

Novo teste em slot temporário: fixture V4 real por arquivo com HP parcial/removido→load/save/reopen emV1 sem perdas, sem recovery; outra nova história ativa explicitamenteV2 para piso1/copper1×1/2×2, aproximação/InputEvents, HP2→1→save/reload→0 emoutra célula, um ID/reward, quatro células liberadas, vizinho preservado e terceiro gesto vazio. Geometria é lógica, sem arte sintética aprovada, captura artística ou publicação.

O teste também deve recusar contexto/deltas estrangeiros antes de mutar estado e verificar que carga não sobrescreve o arquivo. Semente externa continua contrato Game ±(2^53−1); codec/dispatcher puros int64 não ampliam automaticamente Save5.

Contratos antigos a ajustar separadamente quando o leitor5 for instalado: `test_save_v4.gd` usa5 como versão futura; o fixture precisa passar a6. Não fabricar rejeição de Save5 válido para conservar esse pressuposto. Testes antigos e runner não são alterados neste draft.

## Fontes congeladas e cópia futura, se autorizada

| Cópia nesta pasta | Destino planejado | SHA-256 |
| --- | --- | --- |
| `game_state.gd` | `scripts/game_state.gd` | `6a5f5c3a044c82f734e735ff0e1b549199d5bd4283fbd5a148374bbabd47fd53` |
| `world.gd` | `scripts/world.gd` | `fb3236e8e2df23d1105a87cca9df5c33e9731f6155ec6a10d6264d7d1ab4214f` |
| `dungeon_persistence.gd` | `scripts/dungeon_persistence.gd` | `d68d18733fef04e2962f6d79ab2e81e53180ce992a32a2548a81ca8e0f1334cf` |
| `test_dungeon_v2_save_flow.gd` | `tests/test_dungeon_v2_save_flow.gd` | `a3c81a9de4aa7bc08d17028c28e7657dd6c557f27f589a892801d37c70ac41ac` |

`persistence_additions.gd.txt` é só fragmento de preparação correspondente à parte nova do arquivo completo; **não** copiar/importar como módulo adicional. O root mantém Main: na construção de inimigos, o delta planejado é substituir apenas `"pos":(Vector2(e.cell)+Vector2(0.5,0.5))*32` por `"pos":world.dungeon_entity_position(e)`. Nenhuma alteração desse Main foi feita pelo autor.

O teste é um script novo que herda somente Driver/aproximação/utilidades do harness de2×2 existente; não chama sua matriz artística. Após instalação futura e delta mínimo do Main, comando previsto: `GodotConsole --headless --path . --script res://tests/test_dungeon_v2_save_flow.gd -- --evidence-root=res://test-results/<pasta_inedita>`. Não executar o caminho documental diretamente nem afirmar cobertura Full05.

Revisão estática final: não existe full encode/decode/BFS por golpe no caminho de progresso; mudança da assinatura completa invalida cache e exige contexto/roster novamente. Os mapas externos permanecem a autoridade única. O hash de imutabilidade do envelope no teste usa JSON normalizado para não confundir int/float após parse com mudança de conteúdo; o digest nativo de layout preserva o contrato do gerador. Validadores/cópias/migrações e transação de recompensa/HP original não foram substituídos por um mecanismo de dupla sincronização.

Limites ainda **sem prova nativa**: parser/import; disponibilidade de duas aproximações naturais do mesmo minério2×2 no piso fixado; bootstrap/Continue/teardown; ida e volta do arquivo real; regressão dos consumidores normais e desempenho. Ausência de aproximações falha o teste sem mover recursos/ator ou alterar terreno. O ensaio verifica posições V2 de inimigos e depois remove a IA deste fixture de recursos, preservando terreno e recursos gerados; não certifica combate. V4 usa APIs autoritativas para preparar HP/removido e arquivo real, não registro inventado como se já fosse save legado migrado.

Leitura final confirmou produção inalterada: Game `f3ae4117…`, World `793ad905…`, Persistence `d11b95cf…`, Main `90904303…`, projeto `5bb294f9…`. O status deste pacote é preparação para revisão, não BL-012.03 concluído ou publicação V2.
