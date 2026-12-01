# Reader v2 — desenho de compatibilidade da família completa

23/10/2026. **Plano somente: nenhum código, arte, engine, perfil ou pointer alterado.** Depende do gate artístico conjunto dos oito starters e, depois, das fontes/gates reais dos três upgrades. A bancada conjunta e o inventário não satisfazem sozinhos esses gates. Não implementar/publicar o adapter para contornar uma retenção de master.

## Diagnóstico e caminho existente

`scripts/semantic_motion.gd::decode_sample/decode_equipment` já recebe dados crus e não precisa consultar seu manifest global para decodificá-los. O decoder transporta canvas/pivô/registro, layers, sockets, `secondary_active`, origem/giro/depth da ferramenta, crop, P/S, aresta e segmentos. `SemanticRenderer.prepare/draw/resolve_commands/world_partition` já aceita retângulos diferentes, segmentos ausentes e ordenação própria. **Não criar outro compositor nem transformar arte para caber no reader.**

O bloqueio está em `scripts/review/mining_family.gd::_read_profile/_clip_shape/_view_shape`: schema1, inferência da direção por prefixos `up_`, `down_right_` etc., projeções fixas em `PROJECTIONS`, quatro geometrias/arestas legadas. Os IDs atuais `north_load`, `e_load`, `south_load`, `ne_load` etc. não seguem aquele vocabulário; N usa48×64/P23,58/S25,52 e arestas por chave. Nem renomear esses IDs nem recortar N para40×56 preserva o que foi aceito. O reader histórico deve continuar recusando os dados incompatíveis.

Produção hoje: `MiningFamilyCatalog.load_production` lê um pointer schema1, exige hash/family_id do perfil e instancia o reader antigo com `require_approved=true`. Main configura uma família, captura `WorkIntent` no início, guarda `active_mining_family`, obtém seu clock/phase, resolve a composição e usa suas texturas na partição. A família é tipada como o script antigo em campos e variáveis locais. O pointer normal está **enabled=true**, perfil histórico `mining_ew_contact01/integration01/profile_approved01.json`, SHA `ee1f568d…598867`; não está apontando aos novos starters e não deve ser desativado silenciosamente para testar v2.

## Arquitetura proposta e limite de alteração

Criar **`scripts/review/mining_family_v2.gd`**, adapter de leitura completo8×4. Para preservar os tipos atuais do Main, a opção mínima é `extends "res://scripts/review/mining_family.gd"`, com `configure_family` sobrescrito usando um validator próprio schema2 e preenchendo o estado normalizado que o runtime herdado consome. Reutilizar `capture`, relógio, revalidação, textura, snapshot e `resolve`, além de `source_check/canonical_texture_hash`. O `capture` herdado já usa `get_script().new()`, portanto mantém o subtipo nas capturas; a composição já passa por SemanticMotion/Renderer. **Isso é um acoplamento explícito aos campos internos do v1 congelado**, não uma interface estável presumida: listar esses campos e provar a equivalência por testes de captura antes de aceitar essa opção.

Os campos envolvidos são `_family_ready`, `_captured`, `_profile`, `_clips`, `_equipment`, `_textures`, `_hashes`, `_pixel_hashes`, `_family_id`; a instância capturada usa ainda `_intent`, `_direction`, `_clip`, `_views`. Não chamar `_read_profile` antigo nem seus validadores de projeção para dados schema2. Não depender de dispatch virtual em métodos estáticos: criar entradas explícitas `validate_profile_v2`/`publication_gate_v2`; o catalog futuro chama `configure_family` na instância selecionada. Se a revisão/parse demonstrar que herança desses estados não é segura, devolver à coordenação a alternativa de protocolo runtime comum e mudança deliberada dos tipos Main; **não afrouxar tipos ou copiar o renderer sem novo plano**.

Nenhuma mudança em SemanticMotion é necessária: o decode cru conserva a fonte. Nenhuma mudança em SemanticRenderer é necessária: ele continua a única autoridade de escala/rounding, acoplamento de pegas, segmentos e comandos. Isso também evita que v2 tenha interpretação diferente entre bancada e jogo.

| Arquivo futuro | Papel / momento |
| --- | --- |
| `scripts/review/mining_family_v2.gd` novo | Validação schema2 completa, normalização literal e compatibilidade runtime; após master starter |
| `tools/build_mining_family_v2.py` novo, pequeno | Montagem metadata-only e hashes, recusando tiers/gates ausentes; nunca desenhar/recolorir/preencher um tier |
| `tests/test_mining_family_v2.gd` novo | Contrato, fontes, geometria, captura imutável e negativos relevantes |
| `tests/fixtures/mining_family_v2_review_main.gd` novo | Seleção explícita isolada de uma família completa; slot próprio, sem trocar pointer normal |
| `scripts/mining_family_catalog.gd` existente | Só na integração futura homologada: dispatch exato v1/v2 por schema do perfil, mantendo v1 idêntico |
| `tests/test_mining_family_v2_publication.gd` novo | Pointer atômico, dispatch e recusa sem fallback; depois do adapter e fontes completas |

Permanecem intocados neste plano e no primeiro desenvolvimento isolado: reader v1, fontes/fixtures/gates N/S/E/SE/SW/W/NE/NW, harnesses congelados, manifest global action_v5/SemanticMotion, SemanticRenderer, Main, Actions/WorkIntent, `tools/play.ps1`, perfil histórico aprovado e `mining_publication.json`. Não adicionar uma detecção automática v2 em Main enquanto a família é parcial.

## Contrato de dados versionado

Usar um perfil novo `assets/art/action_v6/mining_lunavale_family01/profile_pending01.json`, com `schema_version:2`, `reader_id:"mining_family_v2"`, family_id próprio, oito direções exatas e quatro mapas `equipment[starter|copper|iron|lunar][view_id]`. Uma coleção `starter_sources01.json` anterior continua sendo **coleção de oito starters**, com schema diferente; nunca deve passar na entrada de família completa.

O perfil referencia um **contrato de master novo por path+SHA**, montado somente após aceite conjunto. Esse contrato contém os oito fixture paths/SHA e gates apropriados, os40view_ids e seu vínculo explícito `{direction,key,body_dataset_id}`, os clocks e a assinatura literal de cada chave. Direção vem desse mapa: nenhuma operação de prefixo/sufixo ou alias decide para qual corpo uma ferramenta vai. Há40view_ids únicos no conjunto e40por tier, total160entradas de equipamento; isso não significa160rasters novos. K2/K3 podem compartilhar crop/PNG apenas quando os dados realmente coincidem.

Cada `directions[direction]` copia literalmente o clip do fixture pinado, incluindo dataset_id corporal, layers/path/rect/depth, sockets/P/S/secondary_active, origem/giro/depth/visible/view_id, canvas64, pivô32,60, registro0,0, escala56, contato e os cinco start_phases. Não regenerar personagem, mover mãos ou normalizar rotações. Comparação semântica de valores JSON, arrays ordenados e tipos booleanos; não depender da ordem de chaves do objeto ou da grafia decimal equivalente. Sem transformar um flag pendente em aprovado no fixture original.

`equipment.dataset_id` deve continuar igual ao **dataset de composição corporal daquela vista**, mesmo quando o nome histórico contém `starter`. `Renderer.prepare` exige essa igualdade. A autoria nova de copper/iron/lunar fica em campo de proveniência separado, por exemplo `authorship_dataset_id`/recibo pinado; não substituir o dataset corporal por um nome de tier e depois relaxar a verificação do renderer. `equipment.id` identifica a entrada/fonte própria; `view_id` mantém o vínculo da chave. Uma nova autoria pode usar novo id por tier, mas não pode trocar corpo/direção por reutilização de nome.

Cada tier fixa path/PNG SHA, dimensões, crop e recibo real da fonte. A origem do crop é a do atlas daquele tier, declarada pelo recibo; não precisa reproduzir a posição absoluta do atlas starter. **Tamanho local, P/S, aresta, working_polygon, escala e segmentos devem corresponder ao contrato geométrico aprovado da mesma chave.** Uma alteração de aresta/silhueta funcional exige novo contrato e QA afetada; o reader não inventa ponto para alcançar a pedra. Validar crop contido na PNG e arte contida no crop conforme recibo; transparência não autoriza deslocar o crop por bbox.

As classes factuais são N48×64; A40×56; B40×48; C40×44; D40×40. SW/W alternam A,A,B,B,C; NE alterna A,A,C,C,C; NW A,A,C,C,D. E/S/SE conservam seus próprios dados A. Arestas variam por chave e vista, inclusive quando P/S coincidem; usar os40registros do inventário como referência documental, nunca a tabela antiga `PROJECTIONS` como default. Ausência de `segments` em N permanece ausência: não inserir `[]`, nem dividir por regra das outras vistas. Nos demais, preservar retângulos locais/ordem/depth_offsets exatamente e deixar Renderer validar cobertura sem overlap. `secondary_active=false` continua false onde foi desenhada a liberação/oclusão; não fazer uma segunda mão aparecer porque há uma pega S no item.

Clocks únicos por direção:475ms em todas; S/SE/SW contato190ms e marcos0/150/190/230/400ms; E/W/N/NE/NW contato140ms e marcos0/100/140/180/400ms. Validar e conservar os valores, sem reescrever clips para fazê-los passar. `snap_elapsed` herdado conserva tolerância numérica declarada; não aproxima contato ao quadro GPU ou ao transporte480ms.

## Fontes, aprovações e carga

O assembler exige32combinações vista×tier reais e seus recibos/gates, além do gate conjunto starter e do parecer conjunto dos quatro tiers. Não preencher mapas ausentes por cópia do starter, alias para outra vista, recolor gerado automaticamente ou tier clamp. Os JSONs antigos pending permanecem evidências literais. O perfil novo registra aprovação externa como referência/lock própria; não depende de trocar todos os flags históricos dos clips para `approved`.

Na validação isolada, pending permite estudar **uma família estruturalmente completa**, sempre com pin explícito e sem seleção normal. Na validação para publicação, exigir top-level aprovado e o lock próprio pinado com escopos/gates correspondentes; um booleano passado pelo chamador não concede aprovação artística. A preparação da publicação verifica as referências transitivas necessárias de QA offline e registra o resultado; um leitor runtime não deve afirmar que reviu imagens só por ler esse lock. Definir explicitamente quais JSONs compactos de contrato/lock serão incluídos no pacote futuro, sem tornar milhares de PNGs de evidência uma dependência runtime ou aceitar seu desaparecimento como dispensa de validação.

Unir `source_hashes` e `source_pixel_hashes` por caminho, recusando colisão de hashes ou entradas faltantes/extras. Calcular hashes canônicos RGBA8 na montagem sem modificar PNG: somente RGB de texels com alfa0 é zerado **na cópia usada para hash**. Alfa e todo pixel visível/parcial continuam exatos. Em ambiente nativo, verificar bytes originais e textura resolvida; em template real, manter a verificação canônica da textura importada e a decisão derivada de `OS.has_feature("template")`. Nenhum flag de perfil/CLI pode simular exportação para ignorar falta de fonte. Um probe desse ramo não certifica Web/Android/iOS ou PCK.

Carregar/validar os arquivos de contrato e fontes uma vez antes de publicar a família; resolver todos os recursos antes de aceitar qualquer vista/tier. A captura guarda cópias privadas do corpo/refs e ferramentas do tier escolhido, reutiliza apenas as texturas já verificadas e continua presa à intenção. Nada consulta alvo ou refaz crop/pega na resolução. O retorno de resolve é consumido pelo caminho já existente de Main e pela partição real de planos; não aplica regras globais de split por compass ou K2/K3.

## Negativos e provas que valem a implementação

| Fronteira | Casos que devem recusar / preservar |
| --- | --- |
| Versão/conjunto | Schema1 no v2 ou2 no v1; reader_id desconhecido; coleção starter recebida como família; uma direção/tier/chave faltando ou extra; view_id duplicado entre vistas |
| Proveniência | Fixture/gate/contrato com hash trocado; fixture de outra vista com mesmo canvas; path PNG com bytes diferentes; cache importado com pixel visível/alfa alterado; índice de fontes incompleto ou caminho igual com dois hashes |
| Corpo literal | Alterar um giro/origem/depth, layer/crop corporal, dataset, flag de mão secundária ou marco de tempo; trocar `false` por0; colocar NaN/INF, Object/Callable ou arrays inválidos |
| Equipamento | N reduzido para40×56; crop fora da PNG; slots de outra chave; alteração de P/S/aresta/segmento; N `segments:[]`; overlap/lacuna de segmentos; equipamento com dataset de outra vista/tier em lugar do corporal |
| Captura | Tier−1/4, família diferente, heading não canônico, origem/região revalidada divergente; mudar equipamento/manifest/configuração após iniciar não altera captura; liberar review afeta apenas o próximo gesto |
| Integração | V2 escolhido explicitamente resolve8×4×5; NPC/outra ferramenta/idle não recebem essa família; corrupção de família habilitada recusa sem fallback; cancelamento/mapa/morte/título preservam contratos existentes |
| Compatibilidade | Fixture v1 aprovado mantém mesmos snapshots/clock/seleção com o catalog futuro; pointer normal v1 continua intacto em todos os testes isolados; shader/textura de hash inválido não desenha metade de personagem |

Preparar casos30/60/144, deltas grandes e1µs antes/depois dos marcos, comparando a mesma amostra/Renderer nas32combinações. Isso prova contrato de clock e dados; a leitura GPU/arte de troca de equipamento, mãos/contato/oclusão, alvo/tamanhos e retorno ao idle exige a matriz e os pareceres do backlog. Não escrever testes que apenas copiem a tabela implementada como oráculo: usar contratos/gates pinados independentes e mutações pontuais que mudariam uma decisão real.

## Integração e publicação futura

1. Fechar master starter e fixar contrato, sem reabrir fontes/gates aprovados em silêncio. Desenvolver/revisar reader v2 e assembler novos com fixtures de teste explicitamente artificiais; eles não contam como tiers artísticos.
2. Produzir os três upgrades e suas gates próprios, montar família completa pending nova e validar o adapter em sessão Main isolada. Provar que a herança funciona com os tipos atuais e que resolve usa o mesmo SemanticRenderer; se falhar, coordenar ajuste do protocolo antes de tocar Main.
3. Somente após família/matriz aprovada, adicionar dispatch exato em `mining_family_catalog.gd`: perfil schema1→reader v1, schema2+reader_id exato→v2; versão desconhecida/corrupta→erro sem fallback. Manter pointer schema1 como envelope path/SHA/family_id; sua versão não é a versão do perfil. Não antecipar `load_production`/switch automático por presença de arquivos.
4. Validar regressão normal v1, carregamento v2 completo e rollback, então preparar pointer novo com perfil/lock hash e publicar uma vez no gate autorizado. A ação já capturada permanece com sua família original; o ponteiro só afeta cargas/próximas sessões conforme contrato existente. Nunca liberar uma direção/tier de cada vez no jogo normal.

## Corte de fontes lidas

| Arquivo | SHA256 neste diagnóstico |
| --- | --- |
| `Starter_family_tiers_inventory01.json` | `759e8c17c1169eb6869c06e57205322bb22100d78baa21c4273010d936f095b4` |
| `scripts/review/mining_family.gd` | `3f4135d5468b29dc4bd977f80ffe91afb715e8ab91a83f60e2e17549ee60997a` |
| `scripts/mining_family_catalog.gd` | `335222681a9e914211cc54e7f995f95016a81033274bd930ec53d97cb07798c6` |
| `scripts/semantic_motion.gd` | `7bc4a9fa1fae937e0b3b5f637e81a7aeda571fbd6449c7ebdf56cb801e356ac4` |
| `scripts/semantic_renderer.gd` | `81ebbe9e27b5d791f7bff5e3cde6bea33c9947bd45156ba8b2753fe9db61d687` |
| `scripts/main.gd` | `90904303cc846edb97db6d4657ba182fe669e2007570d0e0f315982096683807` |
| `assets/art/action_v6/mining_publication.json` | `dc0eaa816b06d3cae50b14b24bf61a4e2ad78594cf62672f0a0d6f42c5a74033` |

Este documento é um desenho de implementação a ser revisado, não prova de parse/herança/runtime nem aceite de família. O trabalho atual termina aqui; E1 e a publicação permanecem nos gates do backlog.
